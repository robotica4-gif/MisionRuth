# Misión Ruth

Experiencia web romántica de aniversario creada con React, Vite y Supabase.

## Requisitos
- Node.js 20 o superior
- Proyecto Supabase con el esquema y funciones SQL incluidos en `supabase/`

## Configuración
Copia `.env.example` como `.env` y completa las variables públicas de Supabase y el correo del administrador. No incluyas claves privadas en el frontend.

```bash
npm install
npm run dev
```

## Producción
```bash
npm run build
```
Configura Render Static Site con `npm install && npm run build` y `dist` como directorio publicado. Mantén el rewrite SPA definido en `public/_redirects`.

Consulta `LEEME_ACTUALIZACION.txt` para los cambios recientes y el procedimiento de despliegue.
