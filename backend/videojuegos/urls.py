from rest_framework.routers import DefaultRouter
from .views import (
    VideojuegoViewSet,
    DispositivoViewSet,
    DistribucionViewSet,
    ServicioViewSet,
    DisponibilidadViewSet
)

router = DefaultRouter()

router.register('videojuegos', VideojuegoViewSet)
router.register('dispositivos', DispositivoViewSet)
router.register('distribuciones', DistribucionViewSet)
router.register('servicios', ServicioViewSet)
router.register('disponibilidades', DisponibilidadViewSet)

urlpatterns = router.urls
