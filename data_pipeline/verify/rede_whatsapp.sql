-- Verify edumaps:rede_whatsapp on pg

BEGIN;

DO $$
BEGIN
  IF to_regclass('clean.rede_whatsapp_contas') IS NULL OR to_regclass('clean.rede_whatsapp_modelos') IS NULL THEN
    RAISE EXCEPTION 'tabelas do WhatsApp da rede ausentes';
  END IF;
  IF has_table_privilege('edumaps_leitor', 'clean.rede_whatsapp_contas', 'SELECT')
     OR has_table_privilege('edumaps_leitor', 'clean.rede_whatsapp_modelos', 'SELECT') THEN
    RAISE EXCEPTION 'edumaps_leitor não pode ler o WhatsApp da rede';
  END IF;
  IF NOT EXISTS (SELECT 1 FROM pg_attribute WHERE attrelid = 'clean.canal_envio_destinatarios'::regclass
                    AND attname = 'wa_cobrada' AND NOT attisdropped) THEN
    RAISE EXCEPTION 'canal_envio_destinatarios.wa_cobrada ausente';
  END IF;
  IF pg_get_constraintdef((SELECT oid FROM pg_constraint WHERE conname = 'canal_envios_canal_check')) NOT LIKE '%whatsapp%' THEN
    RAISE EXCEPTION 'o canal whatsapp não é aceito nos envios';
  END IF;
END $$;

ROLLBACK;
