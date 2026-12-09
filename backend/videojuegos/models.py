from django.db import models


class Dispositivo(models.Model):

    CATEGORIAS = [
        ('consola', 'Consolas de sobremesa'),
        ('pc', 'PC'),
        ('portatil', 'Portátiles'),
        ('movil', 'Móviles'),
        ('vr', 'Realidad virtual'),
    ]

    nombre = models.CharField(max_length=100, unique=True)
    categoria = models.CharField(max_length=20, choices=CATEGORIAS)

    def __str__(self):
        return self.nombre


class Distribucion(models.Model):

    CATEGORIAS = [
        ('pc', 'PC'),
        ('consola', 'Consolas'),
        ('movil', 'Móviles'),
    ]

    nombre = models.CharField(max_length=100, unique=True)
    categoria = models.CharField(max_length=20, choices=CATEGORIAS)

    def __str__(self):
        return self.nombre


class Servicio(models.Model):

    TIPOS = [
        ('suscripcion', 'Suscripción'),
        ('nube', 'Cloud Gaming'),
    ]

    nombre = models.CharField(max_length=100, unique=True)
    tipo = models.CharField(max_length=20, choices=TIPOS)

    def __str__(self):
        return self.nombre


class Disponibilidad(models.Model):

    nombre = models.CharField(max_length=100, unique=True)
    descripcion = models.TextField()

    def __str__(self):
        return self.nombre

class Videojuego(models.Model):

    nombre = models.CharField(max_length=150)
    descripcion = models.TextField()
    imagen = models.ImageField(upload_to='videojuegos/')

    dispositivos = models.ManyToManyField(Dispositivo)
    distribuciones = models.ManyToManyField(Distribucion, blank=True)
    servicios = models.ManyToManyField(Servicio, blank=True)

    disponibilidad = models.ForeignKey(
        Disponibilidad,
        on_delete=models.PROTECT
    )

    def __str__(self):
        return self.nombre