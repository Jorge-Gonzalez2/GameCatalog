from django.contrib.auth.models import User
from django.db.models import ProtectedError
from rest_framework import filters, generics, mixins, status, viewsets
from rest_framework.views import APIView
from rest_framework.permissions import AllowAny
from rest_framework.response import Response
from rest_framework.decorators import api_view, permission_classes
from rest_framework_simplejwt.views import TokenObtainPairView

from .models import (
    Videojuego,
    Dispositivo,
    Distribucion,
    Servicio,
    Disponibilidad,
)
from .permissions import AdminEscribeTodosLeen
from .serializers import (
    VideojuegoSerializer,
    DispositivoSerializer,
    DistribucionSerializer,
    ServicioSerializer,
    DisponibilidadSerializer,
    RegistroSerializer,
    TokenConDatosSerializer,
)


# ---------------------------------------------------------------------------
# 1) ViewSet completo (ModelViewSet): GET lista/detalle, POST, PUT, PATCH, DELETE
# ---------------------------------------------------------------------------
class VideojuegoViewSet(viewsets.ModelViewSet):
    serializer_class = VideojuegoSerializer
    permission_classes = [AdminEscribeTodosLeen]
    filter_backends = [filters.SearchFilter, filters.OrderingFilter]
    search_fields = ['nombre', 'descripcion']
    ordering_fields = ['nombre']

    def get_queryset(self):
        # ORM: select_related/prefetch_related evita consultas N+1
        qs = (
            Videojuego.objects
            .select_related('disponibilidad')
            .prefetch_related('dispositivos', 'distribuciones', 'servicios')
            .order_by('nombre')
        )
        # Filtro opcional /api/videojuegos/?dispositivo=3 (parámetro validado por el ORM)
        params = self.request.query_params
        filtros = {
            'disponibilidad': 'disponibilidad_id',
            'dispositivo': 'dispositivos__id',
            'distribucion': 'distribuciones__id',
            'servicio': 'servicios__id',
        }
        for param, campo in filtros.items():
            valor = params.get(param)
            if valor and valor.isdigit():
                qs = qs.filter(**{campo: int(valor)})
        return qs.distinct()


# ---------------------------------------------------------------------------
# 2) Generics (ListCreateAPIView / RetrieveUpdateDestroyAPIView)
# ---------------------------------------------------------------------------
class DispositivoList(generics.ListCreateAPIView):
    queryset = Dispositivo.objects.all().order_by('nombre')
    serializer_class = DispositivoSerializer
    permission_classes = [AdminEscribeTodosLeen]


class DispositivoDetail(generics.RetrieveUpdateDestroyAPIView):
    queryset = Dispositivo.objects.all()
    serializer_class = DispositivoSerializer
    permission_classes = [AdminEscribeTodosLeen]


class DistribucionList(generics.ListCreateAPIView):
    queryset = Distribucion.objects.all().order_by('nombre')
    serializer_class = DistribucionSerializer
    permission_classes = [AdminEscribeTodosLeen]


class DistribucionDetail(generics.RetrieveUpdateDestroyAPIView):
    queryset = Distribucion.objects.all()
    serializer_class = DistribucionSerializer
    permission_classes = [AdminEscribeTodosLeen]


# ---------------------------------------------------------------------------
# 3) Mixins + GenericViewSet (se elige qué operaciones exponer)
# ---------------------------------------------------------------------------
class ServicioViewSet(
    mixins.ListModelMixin,
    mixins.RetrieveModelMixin,
    mixins.CreateModelMixin,
    mixins.UpdateModelMixin,
    mixins.DestroyModelMixin,
    viewsets.GenericViewSet,
):
    queryset = Servicio.objects.all().order_by('nombre')
    serializer_class = ServicioSerializer
    permission_classes = [AdminEscribeTodosLeen]


class DisponibilidadViewSet(viewsets.ModelViewSet):
    queryset = Disponibilidad.objects.all().order_by('id')
    serializer_class = DisponibilidadSerializer
    permission_classes = [AdminEscribeTodosLeen]

    def destroy(self, request, *args, **kwargs):
        # on_delete=PROTECT: no se puede borrar si hay videojuegos que la usan
        try:
            return super().destroy(request, *args, **kwargs)
        except ProtectedError:
            return Response(
                {'detail': 'No se puede eliminar: hay videojuegos que usan esta disponibilidad.'},
                status=status.HTTP_409_CONFLICT,
            )


class PlataformasView(APIView):
    """GET /api/plataformas/  -> árbol del Anexo 1 (dispositivos, tiendas, servicios)."""
    permission_classes = [AllowAny]

    @staticmethod
    def _agrupar(modelo, serializer, campo, etiquetas):
        grupos = []
        for clave, etiqueta in etiquetas:
            items = modelo.objects.filter(**{campo: clave}).order_by('nombre')
            if items.exists():
                grupos.append({'clave': clave, 'etiqueta': etiqueta,
                               'items': serializer(items, many=True).data})
        return grupos

    def get(self, request):
        return Response({
            'dispositivos': self._agrupar(Dispositivo, DispositivoSerializer, 'categoria', Dispositivo.CATEGORIAS),
            'distribuciones': self._agrupar(Distribucion, DistribucionSerializer, 'categoria', Distribucion.CATEGORIAS),
            'servicios': self._agrupar(Servicio, ServicioSerializer, 'tipo', Servicio.TIPOS),
            'disponibilidades': DisponibilidadSerializer(Disponibilidad.objects.order_by('id'), many=True).data,
        })


# ---------------------------------------------------------------------------
# Autenticación
# ---------------------------------------------------------------------------
class LoginView(TokenObtainPairView):
    """POST /api/auth/login/  ->  {access, refresh, username, is_staff}"""
    serializer_class = TokenConDatosSerializer
    throttle_scope = 'login'


class RegistroView(generics.CreateAPIView):
    """POST /api/auth/registro/  ->  crea un usuario normal (no staff)."""
    queryset = User.objects.all()
    serializer_class = RegistroSerializer
    permission_classes = [AllowAny]
    throttle_scope = 'registro'


@api_view(['GET'])
@permission_classes([AllowAny])
def prueba(request):
    return Response({
        "mensaje": "Django conectado correctamente con React"
    })
