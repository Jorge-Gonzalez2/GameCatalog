import { useState } from 'react';
import '../styles/formularios.css';
import AdminVideojuegos from './admin-videojuegos';
import AdminCatalogo from './admin-catalogo';

// Configuración de cada tabla simple: ruta de la API y campos del formulario
const CATALOGOS = {
    dispositivos: {
        titulo: 'Dispositivos', ruta: '/dispositivos/',
        campos: [
            { name: 'nombre', label: 'Nombre', tipo: 'text' },
            { name: 'categoria', label: 'Categoría', tipo: 'select', opciones: [
                ['consola', 'Consolas de sobremesa'], ['pc', 'PC'], ['portatil', 'Portátiles'],
                ['movil', 'Móviles'], ['vr', 'Realidad virtual'],
            ] },
            { name: 'marca', label: 'Marca (obligatoria en consolas)', tipo: 'text', opcional: true },
        ],
    },
    distribuciones: {
        titulo: 'Distribución digital', ruta: '/distribuciones/',
        campos: [
            { name: 'nombre', label: 'Nombre', tipo: 'text' },
            { name: 'categoria', label: 'Categoría', tipo: 'select', opciones: [
                ['pc', 'PC'], ['consola', 'Consolas'], ['movil', 'Móviles'],
            ] },
        ],
    },
    servicios: {
        titulo: 'Servicios y nube', ruta: '/servicios/',
        campos: [
            { name: 'nombre', label: 'Nombre', tipo: 'text' },
            { name: 'tipo', label: 'Tipo', tipo: 'select', opciones: [
                ['suscripcion', 'Suscripción'], ['nube', 'Cloud Gaming'],
            ] },
        ],
    },
    disponibilidades: {
        titulo: 'Disponibilidades', ruta: '/disponibilidades/',
        campos: [
            { name: 'nombre', label: 'Nombre', tipo: 'text' },
            { name: 'descripcion', label: 'Descripción', tipo: 'textarea' },
        ],
    },
};

function Administracion({ sesion }) {
    const [pestana, setPestana] = useState('videojuegos');

    if (!sesion?.is_staff) {
        return (
            <main className="formulario-caja">
                <p className="mensaje-error">Solo el personal administrador puede ver esta sección.</p>
            </main>
        );
    }

    return (
        <main className="contenedor-admin">
            <h1>Administración</h1>

            <div className="tabs-admin">
                <button className={pestana === 'videojuegos' ? 'activa' : ''} onClick={() => setPestana('videojuegos')}>
                    🎮 Videojuegos
                </button>
                {Object.entries(CATALOGOS).map(([clave, c]) => (
                    <button key={clave} className={pestana === clave ? 'activa' : ''} onClick={() => setPestana(clave)}>
                        {c.titulo}
                    </button>
                ))}
            </div>

            {pestana === 'videojuegos'
                ? <AdminVideojuegos />
                : <AdminCatalogo key={pestana} config={CATALOGOS[pestana]} />}
        </main>
    );
}

export default Administracion;
