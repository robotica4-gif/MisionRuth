-- Misión Ruth: restaurar las cinco preguntas solicitadas.
-- Ejecutar en Supabase > SQL Editor.
UPDATE public.mision_config
SET config = jsonb_set(
  config,
  '{levels}',
  '[
    ["El primer regalo","¿Qué personaje aparece en el recuerdo de nuestro primer regalo?","Stitch","Piensa en el peluche azul de nuestro primer regalo."],
    ["El lugar de nuestra historia","¿En qué lugar te pedí que seas mi enamorada?","Monper","Es el nombre del lugar donde comenzó oficialmente nuestra historia."],
    ["Aquel primer encuentro","¿Qué te di la primera vez que nos conocimos?","Un desarmador","Era una herramienta pequeña que te entregué al conocernos."],
    ["Un detalle dulce","¿Qué suelo darte, por lo general, cuando te veo?","Chocolate","Es un detalle dulce que suele acompañar nuestros encuentros."],
    ["Una última pista","¿Cuál es mi segundo nombre?","Eloy","Jhilver ______."]
  ]'::jsonb,
  true
),
updated_at = now()
WHERE id = 1;

-- Verificar el contenido guardado:
SELECT jsonb_pretty(config->'levels') AS preguntas_actualizadas, updated_at
FROM public.mision_config WHERE id = 1;
