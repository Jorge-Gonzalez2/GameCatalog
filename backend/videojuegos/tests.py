import io
import shutil
import tempfile

from django.contrib.auth.models import User
from django.test import override_settings
from django.core.files.uploadedfile import SimpleUploadedFile
from PIL import Image
from rest_framework.test import APITestCase

from .models import Dispositivo, Disponibilidad, Videojuego


def imagen_falsa(nombre='x.png'):
    buf = io.BytesIO()
    Image.new('RGB', (10, 10), 'red').save(buf, 'PNG')
    return SimpleUploadedFile(nombre, buf.getvalue(), content_type='image/png')


# Las imágenes de prueba van a una carpeta temporal, no a media/
MEDIA_TEMP = tempfile.mkdtemp()


@override_settings(MEDIA_ROOT=MEDIA_TEMP)
class VideojuegoAPITests(APITestCase):
    @classmethod
    def tearDownClass(cls):
        super().tearDownClass()
        shutil.rmtree(MEDIA_TEMP, ignore_errors=True)

    def setUp(self):
        self.admin = User.objects.create_user('admin', password='Admin12345!', is_staff=True)
        self.user = User.objects.create_user('juan', password='Clave12345!')
        d = Dispositivo.objects.create
        self.pc = d(nombre='Windows', categoria='pc', marca='Microsoft')
        self.ps = d(nombre='PS5', categoria='consola', marca='Sony')
        self.xbox = d(nombre='Xbox', categoria='consola', marca='Microsoft')
        self.mac = d(nombre='macOS', categoria='pc', marca='Apple')
        self.movil = d(nombre='Android', categoria='movil', marca='Google')
        c = Disponibilidad.objects.create
        self.multi = c(nombre='Multiplataforma', descripcion='todo')
        self.consola = c(nombre='Exclusivo de consola', descripcion='una marca + PC')
        self.total = c(nombre='Exclusivo total', descripcion='uno')

    def datos(self, **extra):
        d = {
            'nombre': 'Hades', 'descripcion': 'Roguelike de acción mitológico.',
            'imagen': imagen_falsa(),
            'dispositivos': [self.pc.id, self.mac.id, self.movil.id], 'disponibilidad': self.multi.id,
        }
        d.update(extra)
        return d

    def post(self, **extra):
        return self.client.post('/api/videojuegos/', self.datos(**extra), format='multipart')

    def test_get_es_publico(self):
        self.assertEqual(self.client.get('/api/videojuegos/').status_code, 200)
        r = self.client.get('/api/plataformas/')
        self.assertEqual(r.status_code, 200)
        self.assertEqual({g['clave'] for g in r.data['dispositivos']}, {'consola', 'pc', 'movil'})

    def test_post_sin_token_rechazado(self):
        self.assertEqual(self.post().status_code, 401)

    def test_post_cliente_prohibido(self):
        self.client.force_authenticate(self.user)
        self.assertEqual(self.post().status_code, 403)

    def test_crud_admin(self):
        self.client.force_authenticate(self.admin)
        r = self.post()
        self.assertEqual(r.status_code, 201, r.data)
        pk = r.data['id']
        r = self.client.patch(f'/api/videojuegos/{pk}/', {'descripcion': 'Descripción nueva larga.'})
        self.assertEqual(r.status_code, 200)
        r = self.client.put(f'/api/videojuegos/{pk}/', self.datos(nombre='Hades II', imagen=imagen_falsa()), format='multipart')
        self.assertEqual(r.status_code, 200, r.data)
        self.assertEqual(self.client.delete(f'/api/videojuegos/{pk}/').status_code, 204)

    def test_put_sin_imagen_conserva_la_actual(self):
        self.client.force_authenticate(self.admin)
        pk = self.post().data['id']
        antes = Videojuego.objects.get(pk=pk).imagen.name
        datos = self.datos(nombre='Hades editado')
        datos.pop('imagen')
        r = self.client.put(f'/api/videojuegos/{pk}/', datos, format='multipart')
        self.assertEqual(r.status_code, 200, r.data)
        juego = Videojuego.objects.get(pk=pk)
        self.assertEqual(juego.nombre, 'Hades editado')
        self.assertEqual(juego.imagen.name, antes)

    def test_post_sin_imagen_sigue_siendo_obligatoria(self):
        self.client.force_authenticate(self.admin)
        datos = self.datos()
        datos.pop('imagen')
        r = self.client.post('/api/videojuegos/', datos, format='multipart')
        self.assertEqual(r.status_code, 400)
        self.assertIn('imagen', r.data)

    def test_reglas_disponibilidad(self):
        self.client.force_authenticate(self.admin)
        # Exclusivo total con 2 dispositivos
        r = self.post(disponibilidad=self.total.id, dispositivos=[self.pc.id, self.ps.id])
        self.assertIn('dispositivos', r.data)
        # Exclusivo de consola con dos marcas distintas
        r = self.post(disponibilidad=self.consola.id, dispositivos=[self.ps.id, self.xbox.id], imagen=imagen_falsa())
        self.assertEqual(r.status_code, 400)
        # Exclusivo de consola válido: PS5 + PC
        r = self.post(disponibilidad=self.consola.id, dispositivos=[self.ps.id, self.pc.id], imagen=imagen_falsa())
        self.assertEqual(r.status_code, 201, r.data)
        # Multiplataforma con menos de 3
        r = self.post(nombre='Otro', dispositivos=[self.pc.id], imagen=imagen_falsa())
        self.assertEqual(r.status_code, 400)

    def test_otros_validadores(self):
        self.client.force_authenticate(self.admin)
        self.assertIn('nombre', self.post(nombre='12345').data)
        self.assertEqual(self.post(imagen=imagen_falsa('x.gif')).status_code, 400)

    def test_filtros_y_proteccion(self):
        self.client.force_authenticate(self.admin)
        self.post()
        r = self.client.get(f'/api/videojuegos/?disponibilidad={self.multi.id}')
        self.assertEqual(len(r.data), 1)
        r = self.client.get(f'/api/videojuegos/?disponibilidad={self.total.id}')
        self.assertEqual(len(r.data), 0)
        # no se puede borrar una disponibilidad en uso
        r = self.client.delete(f'/api/disponibilidades/{self.multi.id}/')
        self.assertEqual(r.status_code, 409)

    def test_consola_requiere_marca(self):
        self.client.force_authenticate(self.admin)
        r = self.client.post('/api/dispositivos/', {'nombre': 'Consola X', 'categoria': 'consola'})
        self.assertEqual(r.status_code, 400)
        self.assertIn('marca', r.data)

    def test_registro_crea_cliente(self):
        r = self.client.post('/api/auth/registro/', {'username': 'ana', 'email': 'a@a.cl', 'password': '12345678'})
        self.assertEqual(r.status_code, 400)
        r = self.client.post('/api/auth/registro/', {'username': 'ana', 'email': 'a@a.cl', 'password': 'Segura#2026x'})
        self.assertEqual(r.status_code, 201)
        self.assertFalse(User.objects.get(username='ana').is_staff)

    def test_login_devuelve_jwt(self):
        r = self.client.post('/api/auth/login/', {'username': 'admin', 'password': 'Admin12345!'})
        self.assertEqual(r.status_code, 200)
        self.assertIn('access', r.data)
        self.assertTrue(r.data['is_staff'])
