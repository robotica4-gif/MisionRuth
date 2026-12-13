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
1. Crea el proyecto y ejecuta `supabase/schema.sql` en SQL Editor.
2. Ejecuta también `supabase/progress-migration.sql` para habilitar el guardado del avance de Ruth.
3. En Authentication > Users crea tu usuario administrador.
4. Copia su UUID y ejecuta `insert into public.admins(user_id) values ('UUID');`
5. Crea bucket Storage `mision-assets` y déjalo **Private**.
6. Copia Project URL y anon/public key.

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

## Minijuegos y progreso
Cada etapa tiene un minijuego previo: Snake, Pac-Man, dinosaurio saltarín, parejas y 2048. Al superar el juego se revela la pregunta; solo al responder correctamente se entrega el vale. El progreso guarda por separado `gamesWon` y `questionsWon`, tanto en `localStorage` como en Supabase mediante `mision_progress`. Si Ruth gana un juego y cierra la página antes de contestar, al volver encontrará la pregunta pendiente sin repetir el minijuego. El identificador de progreso se conserva en el navegador; para recuperar el avance en otro dispositivo sería necesario añadir una cuenta o un código de recuperación.

Los controles están adaptados a pantallas táctiles. El vale incluye una opción para imprimirlo o guardarlo como PDF desde el navegador. La canción se reproduce después de una acción del usuario por las restricciones de autoplay.
