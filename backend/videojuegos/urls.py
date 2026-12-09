from django.urls import path
from rest_framework.routers import DefaultRouter
from rest_framework_simplejwt.views import TokenRefreshView

from .views import (
    VideojuegoViewSet,
    DispositivoList,
    DispositivoDetail,
    DistribucionList,
    DistribucionDetail,
    ServicioViewSet,
    DisponibilidadViewSet,
    LoginView,
    RegistroView,
    PlataformasView,
    prueba,
)

router = DefaultRouter()
router.register('videojuegos', VideojuegoViewSet, basename='videojuego')
router.register('servicios', ServicioViewSet, basename='servicio')
router.register('disponibilidades', DisponibilidadViewSet, basename='disponibilidad')

urlpatterns = [
    path('prueba/', prueba),
    path('plataformas/', PlataformasView.as_view(), name='plataformas'),
    path('auth/login/', LoginView.as_view(), name='login'),
    path('auth/refresh/', TokenRefreshView.as_view(), name='token_refresh'),
    path('auth/registro/', RegistroView.as_view(), name='registro'),
    path('dispositivos/', DispositivoList.as_view(), name='dispositivo-list'),
    path('dispositivos/<int:pk>/', DispositivoDetail.as_view(), name='dispositivo-detail'),
    path('distribuciones/', DistribucionList.as_view(), name='distribucion-list'),
    path('distribuciones/<int:pk>/', DistribucionDetail.as_view(), name='distribucion-detail'),
] + router.urls
