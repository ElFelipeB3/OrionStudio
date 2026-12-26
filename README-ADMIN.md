# OrionStudio · Panel de proyectos

Esta rama incorpora un panel privado en `/admin` y una API serverless para administrar la sección **Proyectos recientes** de la página pública.

## Incluye

- Inicio de sesión con Supabase Auth.
- Autorización de administrador comprobada en servidor mediante `SUPABASE_ADMIN_EMAILS`.
- Crear, editar, publicar, ocultar y eliminar proyectos.
- Nombre, URL, etiqueta y miniatura por proyecto.
- Crear y eliminar etiquetas.
- Miniaturas guardadas en Supabase Storage; el público reutiliza la imagen guardada y no genera capturas en cada visita.
- Captura automática opcional al crear un proyecto mediante ScreenshotOne.
- Subida manual PNG/JPG/WebP como alternativa.
- API de Vercel con validación de sesión, permisos, URL y tamaño de imagen.
- RLS: el público solo puede leer proyectos visibles; no hay políticas públicas de escritura.
- La página principal mantiene proyectos de respaldo si Supabase todavía no está configurado.

## Preparación única

### 1. Crear el proyecto Supabase

1. Crea un proyecto en Supabase.
2. Abre **SQL Editor**.
3. Ejecuta el archivo completo `supabase/schema.sql`.
4. En **Authentication → Users**, crea el usuario administrador con correo y contraseña.
5. Copia el Project URL, la publishable/anon key y la secret/service-role key desde **Project Settings → API Keys**.

La service-role key tiene privilegios elevados. Solo se configura como variable secreta de Vercel; nunca se copia al HTML, JavaScript del navegador ni repositorio.

### 2. Variables de entorno en Vercel

En el proyecto de Vercel conectado a este repositorio, abre **Settings → Environment Variables** y crea:

| Variable | Valor |
|---|---|
| `SUPABASE_URL` | URL del proyecto Supabase |
| `SUPABASE_ANON_KEY` | Publishable/anon key de Supabase |
| `SUPABASE_SERVICE_ROLE_KEY` | Secret/service-role key de Supabase (**secreta**) |
| `SUPABASE_ADMIN_EMAILS` | Correo autorizado para administrar; varios correos separados por coma |
| `SCREENSHOTONE_ACCESS_KEY` | Opcional. API key de ScreenshotOne para capturar miniaturas |

Aplica las variables a Production, Preview y Development según necesites y vuelve a desplegar.

Sin `SCREENSHOTONE_ACCESS_KEY`, el panel permite subir la miniatura manualmente. Si ScreenshotOne no logra capturar una página, se guarda el proyecto sin imagen para que puedas subirla después.

### 3. Acceder al panel

Abre `https://TU-DOMINIO/admin`, inicia sesión con el usuario creado en Supabase y autorizado en `SUPABASE_ADMIN_EMAILS`.

El formulario admite miniaturas PNG, JPG y WebP de hasta 5 MB. Las capturas automáticas se convierten a WebP y se guardan una sola vez en Storage.

## Seguridad

- No hay contraseñas ni claves privadas dentro del cliente.
- Cada mutación exige un access token válido de Supabase y un correo incluido en la allowlist del servidor.
- Las funciones de Vercel usan la service-role key únicamente en servidor.
- Las políticas RLS no permiten escrituras públicas.
- Los visitantes anónimos reciben únicamente proyectos con `is_visible = true`.
- El panel incluye `noindex`, pero la privacidad depende de la autenticación y autorización, no de ocultar la URL.

## Precios

El precio del Plan Básico en USD se actualizó a **45 USD**. Su valor mostrado en COP se dejó como estaba (**$150.000 COP**) porque no se indicó un nuevo importe COP ni una tasa de conversión que deba fijarse. El Plan Orión permanece en **95 USD**.

## Despliegue y revisión

Los cambios están en la rama `feature/orionstudio-admin-performance`. El dominio y DNS de Hostinger no necesitan cambios para este panel: Vercel sirve la web y las funciones, mientras Supabase aporta autenticación, base de datos y almacenamiento.

Después de configurar Supabase y las variables de entorno, prueba:
- `/api/config` debe devolver `configured: true`.
- `/api/projects` sin sesión solo debe listar proyectos visibles.
- `/admin` debe exigir inicio de sesión.
- Crear un proyecto debe persistirlo en Supabase y la web pública debe mostrarlo.
