from django.shortcuts import render
from rest_framework.decorators import api_view
from rest_framework.response import Response

from rest_framework import viewsets

from .models import (
    Videojuego,
    Dispositivo,
    Distribucion,
    Servicio,
    Disponibilidad
)
from .serializers import (
    VideojuegoSerializer,
    DispositivoSerializer,
    DistribucionSerializer,
    ServicioSerializer,
    DisponibilidadSerializer
)


class VideojuegoViewSet(viewsets.ModelViewSet):
    queryset = Videojuego.objects.all()
    serializer_class = VideojuegoSerializer


class DispositivoViewSet(viewsets.ModelViewSet):
    queryset = Dispositivo.objects.all()
    serializer_class = DispositivoSerializer


class DistribucionViewSet(viewsets.ModelViewSet):
    queryset = Distribucion.objects.all()
    serializer_class = DistribucionSerializer


class ServicioViewSet(viewsets.ModelViewSet):
    queryset = Servicio.objects.all()
    serializer_class = ServicioSerializer


class DisponibilidadViewSet(viewsets.ModelViewSet):
    queryset = Disponibilidad.objects.all()
    serializer_class = DisponibilidadSerializer


@api_view(['GET'])
def prueba(request):
    return Response({
        "mensaje": "Django conectado correctamente con React"
    })
