"""
Crea una portada de relleno (con degradado y el título) para cada videojuego
cuyo archivo de imagen no exista en media/. Útil después de importar data.sql.
Las imágenes que ya existen NO se tocan: reemplázalas tú con las reales.

Uso:  python manage.py portadas_faltantes
"""
import shutil
import tempfile
from pathlib import Path

from django.core.management.base import BaseCommand

from videojuegos.models import Videojuego
from .poblar_datos import Command as Poblar, COLORES


class Command(BaseCommand):
    help = 'Genera portadas de relleno para los juegos sin archivo de imagen.'

    def handle(self, *args, **opts):
        creadas = saltadas = 0
        with tempfile.TemporaryDirectory() as tmp:
            for i, juego in enumerate(Videojuego.objects.all()):
                if juego.imagen and juego.imagen.storage.exists(juego.imagen.name):
                    continue
                destino = Path(juego.imagen.storage.path(juego.imagen.name))
                if destino.suffix.lower() != '.png':
                    self.stdout.write(self.style.WARNING(
                        f'Falta {destino.name} ({juego.nombre}): ponla tú, no es .png.'))
                    saltadas += 1
                    continue
                origen = Poblar._portada(Path(tmp), juego.nombre, COLORES[i % len(COLORES)])
                destino.parent.mkdir(parents=True, exist_ok=True)
                shutil.copy(origen, destino)
                creadas += 1
        self.stdout.write(self.style.SUCCESS(f'Portadas creadas: {creadas}. Pendientes: {saltadas}.'))
