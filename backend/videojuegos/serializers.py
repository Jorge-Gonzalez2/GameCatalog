from django.contrib.auth.models import User
from django.contrib.auth.password_validation import validate_password
from rest_framework import serializers
from rest_framework_simplejwt.serializers import TokenObtainPairSerializer

from .models import (
    Videojuego,
    Dispositivo,
    Distribucion,
    Servicio,
    Disponibilidad,
)


class DispositivoSerializer(serializers.ModelSerializer):
    categoria_nombre = serializers.CharField(source='get_categoria_display', read_only=True)

    class Meta:
        model = Dispositivo
        fields = '__all__'

    def validate(self, datos):
        categoria = datos.get('categoria', getattr(self.instance, 'categoria', None))
        marca = datos.get('marca', getattr(self.instance, 'marca', ''))
        if categoria == 'consola' and not (marca or '').strip():
            raise serializers.ValidationError({'marca': 'Las consolas requieren indicar la marca.'})
        return datos


class DistribucionSerializer(serializers.ModelSerializer):
    class Meta:
        model = Distribucion
        fields = '__all__'


class ServicioSerializer(serializers.ModelSerializer):
    class Meta:
        model = Servicio
        fields = '__all__'


class DisponibilidadSerializer(serializers.ModelSerializer):
    class Meta:
        model = Disponibilidad
        fields = '__all__'


class VideojuegoSerializer(serializers.ModelSerializer):
    # Solo lectura: devuelven el detalle (nombre, categoría...) en vez de solo ids.
    # Para escribir (POST/PUT/PATCH) se siguen enviando los ids en los campos normales.
    dispositivos_detalle = DispositivoSerializer(source='dispositivos', many=True, read_only=True)
    distribuciones_detalle = DistribucionSerializer(source='distribuciones', many=True, read_only=True)
    servicios_detalle = ServicioSerializer(source='servicios', many=True, read_only=True)
    disponibilidad_detalle = DisponibilidadSerializer(source='disponibilidad', read_only=True)

    class Meta:
        model = Videojuego
        fields = '__all__'

    def __init__(self, *args, **kwargs):
        super().__init__(*args, **kwargs)
        # La imagen es obligatoria solo al CREAR. Al editar (PUT) es opcional:
        # si no se envía una nueva, se conserva la que el juego ya tiene.
        if isinstance(self.instance, Videojuego):
            self.fields['imagen'].required = False

    # --- Validadores a nivel de campo -------------------------------------
    def validate_nombre(self, valor):
        valor = valor.strip()
        existe = Videojuego.objects.filter(nombre__iexact=valor)
        if self.instance:
            existe = existe.exclude(pk=self.instance.pk)
        if existe.exists():
            raise serializers.ValidationError('Ya existe un videojuego con ese nombre.')
        return valor

    def validate_descripcion(self, valor):
        if len(valor.strip()) < 10:
            raise serializers.ValidationError('La descripción debe tener al menos 10 caracteres.')
        return valor.strip()

    def validate_dispositivos(self, valor):
        if not valor:
            raise serializers.ValidationError('Debes indicar al menos un dispositivo.')
        return valor

    # --- Validador a nivel de objeto: reglas de "Tipos de disponibilidad" (Anexo 1)
    def validate(self, datos):
        disponibilidad = datos.get('disponibilidad', getattr(self.instance, 'disponibilidad', None))
        dispositivos = datos.get('dispositivos')
        if dispositivos is None and self.instance:
            dispositivos = list(self.instance.dispositivos.all())
        if not disponibilidad or not dispositivos:
            return datos

        tipo = disponibilidad.nombre.lower()
        if tipo == 'exclusivo total':
            # Disponible únicamente en UNA plataforma específica.
            if len(dispositivos) != 1:
                raise serializers.ValidationError({
                    'dispositivos': 'Un juego "Exclusivo total" debe estar en exactamente un dispositivo.'
                })
        elif tipo == 'exclusivo de consola':
            # Una sola marca de consola + PC.
            consolas = [d for d in dispositivos if d.categoria == 'consola']
            otros = [d for d in dispositivos if d.categoria not in ('consola', 'pc')]
            marcas = {d.marca.strip().lower() for d in consolas}
            if not consolas or len(marcas) != 1 or otros:
                raise serializers.ValidationError({
                    'dispositivos': 'Un "Exclusivo de consola" debe estar en consolas de una sola marca (y opcionalmente PC).'
                })
        elif tipo == 'multiplataforma':
            if len(dispositivos) < 3:
                raise serializers.ValidationError({
                    'dispositivos': 'Un juego "Multiplataforma" debe estar en al menos 3 dispositivos.'
                })
        return datos


class RegistroSerializer(serializers.ModelSerializer):
    password = serializers.CharField(write_only=True, min_length=8)

    class Meta:
        model = User
        fields = ('id', 'username', 'email', 'password')

    def validate_email(self, valor):
        if valor and User.objects.filter(email__iexact=valor).exists():
            raise serializers.ValidationError('Ese correo ya está registrado.')
        return valor

    def validate(self, datos):
        # Reutiliza los validadores de contraseña de Django (AUTH_PASSWORD_VALIDATORS)
        usuario = User(username=datos.get('username'), email=datos.get('email', ''))
        try:
            validate_password(datos['password'], usuario)
        except Exception as e:
            raise serializers.ValidationError({'password': list(getattr(e, 'messages', [str(e)]))})
        return datos

    def create(self, datos):
        # create_user hashea la contraseña (nunca se guarda en texto plano)
        return User.objects.create_user(**datos)


class TokenConDatosSerializer(TokenObtainPairSerializer):
    """Login JWT: además de access/refresh devuelve quién es el usuario."""

    def validate(self, attrs):
        datos = super().validate(attrs)
        datos['username'] = self.user.username
        datos['is_staff'] = self.user.is_staff
        return datos
