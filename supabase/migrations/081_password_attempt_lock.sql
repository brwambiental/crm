-- CRM: 3 senhas erradas em 15 minutos bloqueiam a conta por 15 minutos. Redefinir a senha libera na hora.
BEGIN;
CREATE SCHEMA IF NOT EXISTS seguranca;
CREATE TABLE IF NOT EXISTS seguranca.senha_errada (user_id uuid PRIMARY KEY REFERENCES auth.users ON DELETE CASCADE,
  desde timestamptz NOT NULL DEFAULT now(), erros int NOT NULL DEFAULT 1, bloqueado_ate timestamptz);
ALTER TABLE seguranca.senha_errada ENABLE ROW LEVEL SECURITY;
CREATE OR REPLACE FUNCTION seguranca.tentativa_de_senha(event jsonb) RETURNS jsonb
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
DECLARE u uuid := (event->>'user_id')::uuid; r seguranca.senha_errada;
BEGIN
  SELECT * INTO r FROM seguranca.senha_errada WHERE user_id=u FOR UPDATE;
  IF r.bloqueado_ate IS NULL OR r.bloqueado_ate <= now() THEN
    IF (event->>'valid')::boolean THEN
      DELETE FROM seguranca.senha_errada WHERE user_id=u;
      RETURN '{"decision":"continue"}'::jsonb;
    END IF;
    INSERT INTO seguranca.senha_errada AS s (user_id) VALUES (u) ON CONFLICT (user_id) DO UPDATE SET
      desde = CASE WHEN s.bloqueado_ate IS NOT NULL OR s.desde < now()-interval '15 minutes' THEN now() ELSE s.desde END,
      erros = CASE WHEN s.bloqueado_ate IS NOT NULL OR s.desde < now()-interval '15 minutes' THEN 1 ELSE s.erros+1 END,
      bloqueado_ate = NULL RETURNING * INTO r;
    IF r.erros < 3 THEN RETURN '{"decision":"continue"}'::jsonb; END IF;
    UPDATE seguranca.senha_errada SET bloqueado_ate = now()+interval '15 minutes' WHERE user_id=u;
  END IF;
  RETURN jsonb_build_object('decision','reject','should_logout_user',false,'message','Muitas tentativas. Aguarde 15 minutos ou redefina a senha.');
END $$;
CREATE OR REPLACE FUNCTION seguranca.liberar_ao_trocar_senha() RETURNS trigger
LANGUAGE plpgsql SECURITY DEFINER SET search_path = '' AS $$
BEGIN DELETE FROM seguranca.senha_errada WHERE user_id=NEW.id; RETURN NEW; END $$;
DROP TRIGGER IF EXISTS liberar_ao_trocar_senha ON auth.users;
CREATE TRIGGER liberar_ao_trocar_senha AFTER UPDATE OF encrypted_password ON auth.users FOR EACH ROW
  WHEN (OLD.encrypted_password IS DISTINCT FROM NEW.encrypted_password) EXECUTE FUNCTION seguranca.liberar_ao_trocar_senha();
REVOKE ALL ON FUNCTION seguranca.tentativa_de_senha(jsonb), seguranca.liberar_ao_trocar_senha() FROM PUBLIC, anon, authenticated;
REVOKE ALL ON SCHEMA seguranca FROM PUBLIC;
GRANT USAGE ON SCHEMA seguranca TO supabase_auth_admin;
GRANT EXECUTE ON FUNCTION seguranca.tentativa_de_senha(jsonb) TO supabase_auth_admin;
COMMIT;
