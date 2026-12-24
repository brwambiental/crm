-- One account per country. NULL = an ordinary account (a new user's own
-- workspace); a country code marks the account that serves that country.
ALTER TABLE public.accounts ADD COLUMN IF NOT EXISTS country TEXT;
ALTER TABLE public.accounts DROP CONSTRAINT IF EXISTS accounts_country_format;
ALTER TABLE public.accounts ADD CONSTRAINT accounts_country_format CHECK (country ~ '^[A-Z]{2}$');
CREATE UNIQUE INDEX IF NOT EXISTS idx_accounts_one_per_country ON public.accounts (country) WHERE country IS NOT NULL;

-- Members cannot move their own account to another country.
CREATE OR REPLACE FUNCTION public.enforce_account_identity_columns()
RETURNS TRIGGER
LANGUAGE plpgsql
SET search_path = public
AS $$
BEGIN
  IF (NEW.owner_user_id IS DISTINCT FROM OLD.owner_user_id
      OR NEW.id IS DISTINCT FROM OLD.id
      OR NEW.created_at IS DISTINCT FROM OLD.created_at
      OR NEW.country IS DISTINCT FROM OLD.country)
     AND current_user = 'authenticated'
  THEN
    RAISE EXCEPTION
      'owner_user_id, id, created_at and country cannot be changed directly; use transfer_account_ownership'
      USING ERRCODE = 'insufficient_privilege';
  END IF;
  RETURN NEW;
END;
$$;

-- Opens a country: the owner's own (empty) account becomes the country's.
-- Run by the technical owner in the database; no app role can call it.
CREATE SCHEMA IF NOT EXISTS seguranca;
REVOKE ALL ON SCHEMA seguranca FROM PUBLIC;
CREATE OR REPLACE FUNCTION seguranca.abrir_pais(p_country TEXT, p_name TEXT, p_currency TEXT, p_owner_email TEXT)
RETURNS UUID
LANGUAGE plpgsql
SET search_path = ''
AS $$
DECLARE
  v_account public.accounts;
  v_owner UUID;
BEGIN
  SELECT id INTO v_owner FROM auth.users WHERE lower(email) = lower(trim(p_owner_email));
  IF v_owner IS NULL THEN
    RAISE EXCEPTION 'Não existe usuário com o e-mail %', p_owner_email;
  END IF;
  SELECT a.* INTO v_account FROM public.accounts a
    JOIN public.profiles p ON p.account_id = a.id AND p.user_id = v_owner
   WHERE a.owner_user_id = v_owner FOR UPDATE OF a;
  IF v_account.id IS NULL THEN
    RAISE EXCEPTION '% participa da conta de outra pessoa; use alguém sem conta', p_owner_email;
  END IF;
  IF v_account.country IS NOT NULL AND v_account.country <> upper(p_country) THEN
    RAISE EXCEPTION '% já é responsável por %', p_owner_email, v_account.country;
  END IF;
  UPDATE public.accounts SET country = upper(p_country), name = p_name, default_currency = upper(p_currency)
   WHERE id = v_account.id;
  RETURN v_account.id;
END;
$$;
REVOKE ALL ON FUNCTION seguranca.abrir_pais(TEXT, TEXT, TEXT, TEXT) FROM PUBLIC, anon, authenticated, service_role;
