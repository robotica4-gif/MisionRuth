# Misión Ruth — primera versión
React + Vite + Framer Motion + Supabase. Incluye fotos aportadas, portada, carta, galería, cinco retos y vales.

## Local
```bash
npm install
cp .env.example .env
npm run dev
```
Sin Supabase funciona en modo demostración con bloqueo local. Para producción configura Supabase.

## Supabase
1. Crea proyecto y ejecuta `supabase/schema.sql` en SQL Editor.
2. En Authentication > Users crea tu usuario administrador.
3. Copia su UUID y ejecuta `insert into public.admins(user_id) values ('UUID');`
4. Crea bucket Storage `mision-assets` y déjalo **Private**.
5. Copia Project URL y anon/public key.

En Render configura:
- `VITE_SUPABASE_URL`
- `VITE_SUPABASE_ANON_KEY`

No uses nunca la service_role key en el frontend.

## Render Static Site
Conecta el repositorio GitHub:
- Build command: `npm install && npm run build`
- Publish directory: `dist`

## Fecha y privacidad
La función RPC `get_mision_config()` libera configuración después del 14/12/2026 a las 00:00 `America/Lima`. La política Storage permite leer archivos del bucket privado solo desde esa fecha. No subas las fotos a un repositorio público si quieres mantenerlas privadas; elimina los archivos de `public/` y sube las fotos al bucket privado antes de producción, y ajusta las URLs de la galería desde el panel.

## Alcance de esta primera versión
El progreso de retos se mantiene temporalmente en memoria y se pierde al recargar. El panel permite guardar el mensaje y firma y subir fotos/audio, pero el editor avanzado de preguntas y premios y la persistencia del progreso son mejoras de la siguiente iteración. La canción se reproduce después de una acción del usuario por las restricciones de autoplay del navegador.
