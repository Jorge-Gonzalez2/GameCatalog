from django.contrib import admin

from .models import Videojuego, Dispositivo, Distribucion, Servicio, Disponibilidad

admin.site.register(Dispositivo)
admin.site.register(Distribucion)
admin.site.register(Servicio)
admin.site.register(Disponibilidad)


@admin.register(Videojuego)
class VideojuegoAdmin(admin.ModelAdmin):
    list_display = ('nombre', 'disponibilidad')
    search_fields = ('nombre',)
