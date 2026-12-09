"""
Exporta el catálogo ACTUAL de la base de datos a un archivo .sql (INSERT ... SELECT),
con los nombres de imagen reales (incluidas las subidas desde el panel).

Uso:
    python manage.py exportar_catalogo                  -> escribe sql/data.sql
    python manage.py exportar_catalogo --salida otro.sql

Además lista los archivos de media/videojuegos/ que ningún juego usa
(para que puedas borrarlos antes de subir el proyecto a GitHub).
"""
from pathlib import Path

from django.conf import settings
from django.core.management.base import BaseCommand

from videojuegos.models import (
    Videojuego, Dispositivo, Distribucion, Servicio, Disponibilidad,
)

CABECERA = """-- =====================================================================
--  GameCatalog - datos del catalogo (exportado con: manage.py exportar_catalogo)
--  Compatible con MySQL / MariaDB (phpMyAdmin) y SQLite.
--
--  COMO USARLO
--   1) python manage.py migrate        (crea las tablas)
--   2) Importar este archivo en phpMyAdmin (codificacion utf-8)
--   3) python manage.py createsuperuser   (crea tu usuario administrador)
--
--  Es re-ejecutable: al comienzo BORRA el contenido de las tablas del catalogo
--  y lo vuelve a cargar. No toca a los usuarios.
--
--  COMO AGREGAR UN JUEGO: copia un bloque "-- JUEGO: ..." completo y cambia los textos.
--  Se enlazan por NOMBRE, no hace falta saber ningun id.
--    Multiplataforma      -> 3 o mas dispositivos
--    Exclusivo de consola -> consolas de UNA sola marca (+ PC opcional)
--    Exclusivo total      -> exactamente 1 dispositivo
-- =====================================================================

-- ---- Limpieza (orden: primero tablas intermedias) ----
DELETE FROM videojuegos_videojuego_dispositivos;
DELETE FROM videojuegos_videojuego_distribuciones;
DELETE FROM videojuegos_videojuego_servicios;
DELETE FROM videojuegos_videojuego;
DELETE FROM videojuegos_dispositivo;
DELETE FROM videojuegos_distribucion;
DELETE FROM videojuegos_servicio;
DELETE FROM videojuegos_disponibilidad;
"""


def q(texto):
    return "'" + str(texto).replace("\\", "\\\\").replace("'", "''") + "'"


def lista(nombres):
    return ', '.join(q(n) for n in nombres)


class Command(BaseCommand):
    help = 'Exporta el catalogo actual a un archivo .sql con los INSERT.'

    def add_arguments(self, parser):
        parser.add_argument('--salida', default=str(Path(settings.BASE_DIR) / 'sql' / 'data.sql'))

    def handle(self, *args, **opts):
        L = [CABECERA, '-- ---- Disponibilidades ----']
        for d in Disponibilidad.objects.order_by('id'):
            L.append(f"INSERT INTO videojuegos_disponibilidad (nombre, descripcion) VALUES ({q(d.nombre)}, {q(d.descripcion)});")
        L.append('\n-- ---- Dispositivos (hardware) ----')
        for d in Dispositivo.objects.order_by('id'):
            L.append(f"INSERT INTO videojuegos_dispositivo (nombre, categoria, marca) VALUES ({q(d.nombre)}, {q(d.categoria)}, {q(d.marca)});")
        L.append('\n-- ---- Distribucion digital (tiendas) ----')
        for d in Distribucion.objects.order_by('id'):
            L.append(f"INSERT INTO videojuegos_distribucion (nombre, categoria) VALUES ({q(d.nombre)}, {q(d.categoria)});")
        L.append('\n-- ---- Servicios y nube ----')
        for s in Servicio.objects.order_by('id'):
            L.append(f"INSERT INTO videojuegos_servicio (nombre, tipo) VALUES ({q(s.nombre)}, {q(s.tipo)});")

        L.append('\n-- ---- Videojuegos ----')
        usadas = set()
        juegos = (Videojuego.objects.select_related('disponibilidad')
                  .prefetch_related('dispositivos', 'distribuciones', 'servicios').order_by('id'))
        for j in juegos:
            usadas.add(j.imagen.name)
            L.append(f"\n-- JUEGO: {j.nombre}")
            L.append('INSERT INTO videojuegos_videojuego (nombre, descripcion, imagen, disponibilidad_id)')
            L.append(f"SELECT {q(j.nombre)}, {q(j.descripcion)}, {q(j.imagen.name)}, id FROM videojuegos_disponibilidad WHERE nombre = {q(j.disponibilidad.nombre)};")
            for tabla, col, tbl2, items in (
                ('dispositivos', 'dispositivo', 'videojuegos_dispositivo', j.dispositivos.all()),
                ('distribuciones', 'distribucion', 'videojuegos_distribucion', j.distribuciones.all()),
                ('servicios', 'servicio', 'videojuegos_servicio', j.servicios.all()),
            ):
                nombres = [x.nombre for x in items]
                if nombres:
                    L.append(f'INSERT INTO videojuegos_videojuego_{tabla} (videojuego_id, {col}_id)')
                    L.append(f"SELECT v.id, x.id FROM videojuegos_videojuego v JOIN {tbl2} x ON x.nombre IN ({lista(nombres)}) WHERE v.nombre = {q(j.nombre)};")

        salida = Path(opts['salida'])
        salida.parent.mkdir(parents=True, exist_ok=True)
        salida.write_text('\n'.join(L) + '\n', encoding='utf-8')
        self.stdout.write(self.style.SUCCESS(f'Exportado: {salida}  ({juegos.count()} videojuegos)'))

        # Archivos de imagen que ningún juego usa
        carpeta = Path(settings.MEDIA_ROOT) / 'videojuegos'
        sobrantes = sorted(
            f.name for f in carpeta.glob('*')
            if f.is_file() and f'videojuegos/{f.name}' not in usadas
        ) if carpeta.exists() else []
        faltantes = sorted(n for n in usadas if not (Path(settings.MEDIA_ROOT) / n).exists())
        if faltantes:
            self.stdout.write(self.style.ERROR('Juegos cuya imagen NO existe en disco:'))
            [self.stdout.write(f'   {n}') for n in faltantes]
        if sobrantes:
            self.stdout.write(self.style.WARNING(f'Imágenes que ningún juego usa ({len(sobrantes)}), puedes borrarlas:'))
            [self.stdout.write(f'   media/videojuegos/{n}') for n in sobrantes]
        else:
            self.stdout.write('No hay imágenes sin usar.')
