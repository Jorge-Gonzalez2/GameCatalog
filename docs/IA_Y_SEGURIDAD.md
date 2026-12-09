# Uso de IA y aspectos de seguridad

Documento de apoyo para la Evaluación Sumativa N°4 (criterios 3.1.2 y 3.1.4 y "poblamiento del modelo vía IA").

## 1. Poblamiento del modelo de datos vía IA
- A partir del **Anexo 1** se le pidió a una herramienta de IA (Claude) generar los datos de ejemplo:
  14 dispositivos, 11 tiendas, 7 servicios/nube, 3 tipos de disponibilidad y 35 videojuegos reales
  repartidos para que **cada filtro tenga al menos 2 resultados**.
- Resultado: `backend/sql/data.sql` (importable en MySQL/MariaDB) y el comando `python manage.py poblar_datos`.
- Se verificó que cada juego cumpla las reglas de disponibilidad (ver sección 3).

## 2. Recomendaciones de seguridad generadas con IA y dónde se aplicaron

| Recomendación | Dónde está aplicada |
|---|---|
| Autenticación **JWT** (access de 30 min + refresh de 1 día) en vez de sesiones | `settings.py` → `SIMPLE_JWT`, `REST_FRAMEWORK` |
| Principio de mínimo privilegio: lectura pública, **escritura solo para staff** | `videojuegos/permissions.py` (`AdminEscribeTodosLeen`) |
| Registro siempre crea un **cliente** (`is_staff=False`); no se puede registrar un admin desde la web | `RegistroSerializer` + `create_user` |
| Contraseñas **hasheadas** y validadas con los validadores de Django | `create_user`, `validate_password` en `serializers.py` |
| **Límite de intentos** (throttling) en login y registro contra fuerza bruta | `DEFAULT_THROTTLE_RATES` + `throttle_scope` en `views.py` |
| **Serializers** como capa de validación de toda entrada | `videojuegos/serializers.py` |
| **Validadores personalizados**: nombre, tipo y peso de imagen (3 MB, extensiones permitidas) | `videojuegos/validators.py` |
| **Reglas de negocio** de disponibilidad validadas en el servidor | `VideojuegoSerializer.validate()` |
| **ORM parametrizado** (sin SQL concatenado); los filtros por URL aceptan solo enteros | `VideojuegoViewSet.get_queryset()` |
| **CORS restringido** a los orígenes del frontend | `settings.py` → `CORS_ALLOWED_ORIGINS` |
| Borrado protegido: no se elimina una disponibilidad en uso (HTTP 409) | `on_delete=PROTECT` + `DisponibilidadViewSet.destroy` |
| Pruebas automáticas de permisos (401/403), validadores y flujo CRUD | `videojuegos/tests.py` (`python manage.py test`) |

Sobre **CSRF**: el middleware de Django está activo (lo usa el panel `/admin/`). La API usa JWT en la cabecera
`Authorization: Bearer ...` y no cookies de sesión, por lo que no es vulnerable a CSRF.

## 3. Reglas de disponibilidad (Anexo 1)
- **Multiplataforma**: al menos 3 dispositivos.
- **Exclusivo de consola**: consolas de una sola marca (+ PC opcional).
- **Exclusivo total**: exactamente 1 dispositivo.

## 4. Limitaciones conocidas (entorno de desarrollo)
- `DEBUG=True` y `SECRET_KEY` de ejemplo: en producción deben ir en variables de entorno.
- El token se guarda en `localStorage` (simple para el ejercicio); en producción se preferirían cookies `HttpOnly`.
- Sin HTTPS en desarrollo.
- Credenciales de base de datos de XAMPP por defecto (`root` sin clave).

## 5. Prompts utilizados
> Pegar aquí los prompts reales que usaste con la IA (datos, seguridad, validadores, vistas, React)
> y una línea sobre qué se aprovechó o se descartó de cada respuesta.

1. ...
2. ...
