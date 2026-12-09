# GameCatalog (Django REST + React + MariaDB)

Catálogo de videojuegos organizado según el Anexo 1: por dispositivo, por distribución digital,
por servicios y nube, y por tipo de disponibilidad (multiplataforma / exclusivo de consola / exclusivo total).

## Requisitos
Python 3.12+, Node 20+, XAMPP (MySQL/MariaDB) y `mysqlclient`.

## 1) Base de datos
1. Iniciar MySQL en XAMPP.
2. En phpMyAdmin crear la base `db_gamecatalog` (cotejamiento `utf8mb4_general_ci`).
   Usuario `root` sin contraseña (se puede cambiar en `backend/config/settings.py`, bloque `DATABASES`).

## 2) Backend
```
cd backend
pip install -r requirements.txt
python manage.py migrate
```
Luego importar `backend/sql/data.sql` en phpMyAdmin (base `db_gamecatalog` → Importar, codificación utf-8).
Las imágenes ya vienen en `backend/media/videojuegos/`.
```
python manage.py createsuperuser      # usuario administrador
python manage.py runserver            # http://127.0.0.1:8000
python manage.py test                 # pruebas automáticas
```

## 3) Frontend
```
cd frontend
npm install
npm run dev                           # http://localhost:5173
```

## Roles
- Registro desde la web crea un **cliente** (solo lectura).
- El **administrador** (`is_staff`) ve la pestaña *Administración* (CRUD de videojuegos y de todos los catálogos).

## Reglas de disponibilidad (validadas en la API)
- Exclusivo total: exactamente 1 dispositivo.
- Exclusivo de consola: consolas de una sola marca (y opcionalmente PC).
- Multiplataforma: al menos 3 dispositivos.

## Endpoints principales
| Método | Ruta | Acceso |
|---|---|---|
| POST | `/api/auth/registro/`, `/api/auth/login/`, `/api/auth/refresh/` | público |
| GET | `/api/plataformas/` (árbol dispositivos / tiendas / servicios) | público |
| GET | `/api/videojuegos/?disponibilidad=&dispositivo=&distribucion=&servicio=` | público |
| GET | `/api/videojuegos/{id}/`, `/api/dispositivos/`, `/api/distribuciones/`, `/api/servicios/`, `/api/disponibilidades/` | público |
| POST / PUT / PATCH / DELETE | los mismos recursos | solo staff con JWT |

## Mantener `data.sql` al día
Si se agregan juegos o imágenes desde el panel, regenerar el SQL con:
```
python manage.py exportar_catalogo
```
(también lista las imágenes de `media/videojuegos/` que ya no usa ningún juego).
