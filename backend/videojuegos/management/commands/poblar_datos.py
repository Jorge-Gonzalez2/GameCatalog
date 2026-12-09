"""
Pobla la base de datos con datos de ejemplo (generados con apoyo de IA a partir
del Anexo 1: dispositivos, distribución digital, servicios/nube y disponibilidad).

Uso:
    python manage.py poblar_datos
    python manage.py poblar_datos --crear-admin      (crea usuario admin de desarrollo)
"""
import textwrap
from pathlib import Path

from django.conf import settings
from django.contrib.auth.models import User
from django.core.files import File
from django.core.management.base import BaseCommand
from PIL import Image, ImageDraw, ImageFont

from videojuegos.models import (
    Videojuego, Dispositivo, Distribucion, Servicio, Disponibilidad,
)

DISPOSITIVOS = [  # nombre, categoría, marca
    ('PlayStation 5', 'consola', 'Sony'), ('Xbox Series X', 'consola', 'Microsoft'),
    ('Nintendo Switch', 'consola', 'Nintendo'),
    ('Windows', 'pc', 'Microsoft'), ('macOS', 'pc', 'Apple'), ('Linux', 'pc', ''),
    ('Steam Deck', 'portatil', 'Valve'), ('ROG Ally', 'portatil', 'Asus'),
    ('Nintendo Switch Lite', 'portatil', 'Nintendo'),
    ('Legion Go', 'portatil', 'Lenovo'),
    ('Android', 'movil', 'Google'), ('iOS', 'movil', 'Apple'),
    ('Meta Quest', 'vr', 'Meta'), ('PlayStation VR2', 'vr', 'Sony'), ('Valve Index', 'vr', 'Valve'),
]

DISTRIBUCIONES = [
    ('Steam', 'pc'), ('Epic Games Store', 'pc'), ('GOG', 'pc'), ('Xbox App', 'pc'),
    ('EA App', 'pc'), ('Battle.net', 'pc'),
    ('PlayStation Store', 'consola'), ('Microsoft Store', 'consola'), ('Nintendo eShop', 'consola'),
    ('Google Play Store', 'movil'), ('App Store', 'movil'),
]

SERVICIOS = [
    ('Xbox Game Pass', 'suscripcion'), ('PS Plus', 'suscripcion'),
    ('Nintendo Switch Online', 'suscripcion'), ('Apple Arcade', 'suscripcion'),
    ('Xbox Cloud Gaming', 'nube'), ('NVIDIA GeForce Now', 'nube'), ('Amazon Luna', 'nube'),
]

DISPONIBILIDADES = [
    ('Multiplataforma', 'Publicado en casi todos los dispositivos disponibles.'),
    ('Exclusivo de consola', 'Sale en una sola marca de consola + PC.'),
    ('Exclusivo total', 'Disponible únicamente en una plataforma específica.'),
]

# nombre, descripción, imagen (en frontend/public/imagenes, opcional),
# disponibilidad, dispositivos, distribuciones, servicios
VIDEOJUEGOS = [
    ('Elden Ring', 'RPG de acción de mundo abierto creado por FromSoftware y George R. R. Martin.',
     'EldenRing.png', 'Multiplataforma', ['PlayStation 5', 'Xbox Series X', 'Windows'], ['Steam', 'PlayStation Store', 'Microsoft Store'], []),
    ('God of War', 'Kratos viaja junto a su hijo Atreus por los reinos de la mitología nórdica.',
     'GodOfWar.avif', 'Exclusivo de consola', ['PlayStation 5', 'Windows'], ['PlayStation Store', 'Steam'], ['PS Plus']),
    ('Minecraft', 'Construye, explora y sobrevive en un mundo infinito de bloques.',
     'Minecraft.avif', 'Multiplataforma', ['Windows', 'macOS', 'Linux', 'Android', 'iOS', 'Nintendo Switch', 'PlayStation 5', 'Xbox Series X'],
     ['Microsoft Store', 'Google Play Store', 'App Store', 'Nintendo eShop'], ['Xbox Game Pass']),
    ('Halo Infinite', 'El Jefe Maestro regresa en una campaña abierta y multijugador gratuito.',
     None, 'Exclusivo de consola', ['Xbox Series X', 'Windows'], ['Microsoft Store', 'Steam'], ['Xbox Game Pass', 'Xbox Cloud Gaming']),
    ('Forza Horizon 5', 'Carreras de mundo abierto ambientadas en un vibrante México.',
     None, 'Exclusivo de consola', ['Xbox Series X', 'Windows'], ['Microsoft Store', 'Steam'], ['Xbox Game Pass']),
    ('The Legend of Zelda: Breath of the Wild', 'Aventura de mundo abierto con total libertad para explorar Hyrule.',
     None, 'Exclusivo total', ['Nintendo Switch'], ['Nintendo eShop'], ['Nintendo Switch Online']),
    ('Super Mario Odyssey', 'Mario recorre reinos sorprendentes junto a su sombrero Cappy.',
     None, 'Exclusivo total', ['Nintendo Switch'], ['Nintendo eShop'], []),
    ('Fortnite', 'Battle royale gratuito con construcción y eventos en vivo.',
     None, 'Multiplataforma', ['PlayStation 5', 'Xbox Series X', 'Nintendo Switch', 'Windows', 'Android'],
     ['Epic Games Store', 'PlayStation Store', 'Nintendo eShop'], ['Xbox Cloud Gaming', 'NVIDIA GeForce Now']),
    ('Beat Saber', 'Juego de ritmo en realidad virtual: corta bloques al compás de la música.',
     None, 'Multiplataforma', ['Meta Quest', 'PlayStation VR2', 'Valve Index'], ['Steam', 'PlayStation Store'], []),
    ('Stardew Valley', 'Deja la ciudad, hereda una granja y empieza una nueva vida.',
     None, 'Multiplataforma', ['Windows', 'Linux', 'Steam Deck', 'Android', 'iOS', 'Nintendo Switch'],
     ['Steam', 'GOG', 'Google Play Store', 'App Store'], []),
]

COLORES = ['#c0392b', '#2980b9', '#27ae60', '#8e44ad', '#d35400', '#16a085', '#2c3e50']


class Command(BaseCommand):
    help = 'Pobla la base de datos con datos de ejemplo (idempotente).'

    def add_arguments(self, parser):
        parser.add_argument('--crear-admin', action='store_true',
                            help='Crea el superusuario de desarrollo admin / Admin12345!')

    def handle(self, *args, **opts):
        for nombre, cat, marca in DISPOSITIVOS:
            Dispositivo.objects.get_or_create(nombre=nombre, defaults={'categoria': cat, 'marca': marca})
        for nombre, cat in DISTRIBUCIONES:
            Distribucion.objects.get_or_create(nombre=nombre, defaults={'categoria': cat})
        for nombre, tipo in SERVICIOS:
            Servicio.objects.get_or_create(nombre=nombre, defaults={'tipo': tipo})
        for nombre, desc in DISPONIBILIDADES:
            Disponibilidad.objects.get_or_create(nombre=nombre, defaults={'descripcion': desc})

        # Imágenes originales del frontend (si existen)
        carpeta_front = Path(settings.BASE_DIR).parent / 'frontend' / 'public' / 'imagenes'
        carpeta_tmp = Path(settings.MEDIA_ROOT) / 'seed'
        carpeta_tmp.mkdir(parents=True, exist_ok=True)

        creados = 0
        for i, (nombre, desc, img, disp, devs, dists, servs) in enumerate(VIDEOJUEGOS):
            if Videojuego.objects.filter(nombre=nombre).exists():
                continue
            origen = carpeta_front / img if img else None
            if not origen or not origen.exists():
                origen = self._portada(carpeta_tmp, nombre, COLORES[i % len(COLORES)])
            juego = Videojuego(
                nombre=nombre, descripcion=desc,
                disponibilidad=Disponibilidad.objects.get(nombre=disp),
            )
            with open(origen, 'rb') as f:
                juego.imagen.save(origen.name, File(f), save=True)
            juego.dispositivos.set(Dispositivo.objects.filter(nombre__in=devs))
            juego.distribuciones.set(Distribucion.objects.filter(nombre__in=dists))
            juego.servicios.set(Servicio.objects.filter(nombre__in=servs))
            creados += 1

        if opts['crear_admin'] and not User.objects.filter(username='admin').exists():
            User.objects.create_superuser('admin', 'admin@example.com', 'Admin12345!')
            self.stdout.write('Usuario admin creado (clave: Admin12345!) - SOLO DESARROLLO.')

        self.stdout.write(self.style.SUCCESS(f'Listo. Videojuegos creados: {creados}'))

    @staticmethod
    def _fuente(tamano):
        for nombre in ('arialbd.ttf', 'DejaVuSans-Bold.ttf', 'Arial Bold.ttf'):
            try:
                return ImageFont.truetype(nombre, tamano)
            except OSError:
                pass
        try:
            return ImageFont.load_default(size=tamano)
        except TypeError:  # Pillow antiguo
            return ImageFont.load_default()

    @classmethod
    def _portada(cls, carpeta, nombre, color):
        """Genera una portada con degradado y el título cuando no hay imagen real."""
        ruta = carpeta / (''.join(c for c in nombre if c.isalnum()) + '.png')
        ancho, alto = 800, 450
        base = Image.new('RGB', (ancho, alto), color)
        oscuro = Image.new('RGB', (ancho, alto), '#0b1120')
        mascara = Image.linear_gradient('L').resize((ancho, alto))  # negro arriba -> blanco abajo
        img = Image.composite(oscuro, base, mascara)
        d = ImageDraw.Draw(img)
        fuente = cls._fuente(54)
        lineas = textwrap.wrap(nombre, width=16) or [nombre]
        y = (alto - len(lineas) * 66) // 2
        for linea in lineas:
            ancho_linea = d.textlength(linea, font=fuente)
            d.text(((ancho - ancho_linea) / 2, y), linea, fill='white', font=fuente)
            y += 66
        img.save(ruta)
        return ruta
