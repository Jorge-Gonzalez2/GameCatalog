"""Validadores personalizados (criterio E1.6)."""
import os

from django.core.exceptions import ValidationError

EXTENSIONES_PERMITIDAS = ('.jpg', '.jpeg', '.png', '.webp', '.avif')
TAMANO_MAXIMO_MB = 3


def validar_nombre(valor):
    """El nombre no puede ser solo números ni quedar casi vacío."""
    texto = valor.strip()
    if len(texto) < 2:
        raise ValidationError('El nombre debe tener al menos 2 caracteres.')
    if texto.isdigit():
        raise ValidationError('El nombre no puede contener solo números.')


def validar_imagen(archivo):
    """Solo formatos de imagen conocidos y de hasta 3 MB."""
    extension = os.path.splitext(archivo.name)[1].lower()
    if extension not in EXTENSIONES_PERMITIDAS:
        raise ValidationError(
            'Formato no permitido. Usa: ' + ', '.join(EXTENSIONES_PERMITIDAS)
        )
    if archivo.size > TAMANO_MAXIMO_MB * 1024 * 1024:
        raise ValidationError(f'La imagen no puede pesar más de {TAMANO_MAXIMO_MB} MB.')
