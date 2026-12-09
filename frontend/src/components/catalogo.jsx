import { useEffect, useState } from 'react';
import Videojuego from './videojuego.jsx';
import Detalle from './detalle.jsx';
import '../styles/catalogo.css';
import { apiJson, textoErrores } from '../api';
import { claseDisponibilidad } from '../utils';

const SIN_FILTROS = { dispositivo: null, distribucion: null, servicio: null };

// Grupo desplegable del panel lateral (un eje del diagrama)
function Grupo({ titulo, color, grupos, seleccionado, alElegir }) {
    return (
        <details className="grupo" open>
            <summary><span className={`punto ${color}`}></span>{titulo}</summary>
            {grupos.map((g) => (
                <div className="subgrupo" key={g.clave}>
                    <small>{g.etiqueta}</small>
                    <div className="chips">
                        {g.items.map((x) => (
                            <button
                                key={x.id}
                                className={`chip-filtro ${color} ${seleccionado === x.id ? 'activo' : ''}`}
                                onClick={() => alElegir(seleccionado === x.id ? null : x.id)}
                            >
                                {x.nombre}
                            </button>
                        ))}
                    </div>
                </div>
            ))}
        </details>
    );
}

function Catalogo() {
    const [videojuegos, setVideojuegos] = useState([]);
    const [plataformas, setPlataformas] = useState(null);
    const [busqueda, setBusqueda] = useState('');
    const [disponibilidad, setDisponibilidad] = useState(null); // id o null = todas
    const [filtros, setFiltros] = useState(SIN_FILTROS);
    const [abierto, setAbierto] = useState(null);
    const [cargando, setCargando] = useState(true);
    const [error, setError] = useState('');

    useEffect(() => {
        Promise.all([apiJson('/videojuegos/'), apiJson('/plataformas/')])
            .then(([juegos, plat]) => {
                setVideojuegos(juegos);
                setPlataformas(plat);
            })
            .catch((e) => setError(textoErrores(e)))
            .finally(() => setCargando(false));
    }, []);

    const filtrados = videojuegos.filter(
        (j) =>
            j.nombre.toLowerCase().includes(busqueda.toLowerCase()) &&
            (disponibilidad === null || j.disponibilidad === disponibilidad) &&
            (filtros.dispositivo === null || j.dispositivos.includes(filtros.dispositivo)) &&
            (filtros.distribucion === null || j.distribuciones.includes(filtros.distribucion)) &&
            (filtros.servicio === null || j.servicios.includes(filtros.servicio))
    );

    const elegir = (eje) => (id) => setFiltros({ ...filtros, [eje]: id });
    const hayFiltros = Object.values(filtros).some((v) => v !== null);
    const activa = plataformas?.disponibilidades.find((d) => d.id === disponibilidad);
    const contar = (id) => videojuegos.filter((j) => id === null || j.disponibilidad === id).length;

    return (
        <main className="contenedor-catalogo">
            <header className="hero">
                <h1>Catálogo de videojuegos</h1>
                <p className="descripcion">Explora por tipo de disponibilidad y filtra por dispositivo, tienda o servicio.</p>
                <input
                    className="buscador"
                    type="text"
                    placeholder="🔍  Buscar videojuego..."
                    value={busqueda}
                    onChange={(e) => setBusqueda(e.target.value)}
                />
            </header>

            {plataformas && (
                <>
                    <div className="tabs-disp">
                        <button className={`tab-disp ${disponibilidad === null ? 'activa' : ''}`} onClick={() => setDisponibilidad(null)}>
                            Todos <span className="num">{contar(null)}</span>
                        </button>
                        {plataformas.disponibilidades.map((d) => (
                            <button
                                key={d.id}
                                className={`tab-disp ${claseDisponibilidad(d.nombre)} ${disponibilidad === d.id ? 'activa' : ''}`}
                                onClick={() => setDisponibilidad(d.id)}
                            >
                                {d.nombre} <span className="num">{contar(d.id)}</span>
                            </button>
                        ))}
                    </div>
                    <p className="definicion">{activa ? activa.descripcion : 'Mostrando todos los tipos de disponibilidad.'}</p>
                </>
            )}

            {cargando && <p>Cargando...</p>}
            {error && <p className="mensaje-error">{error}</p>}

            {plataformas && (
                <div className="layout">
                    <aside className="panel-filtros">
                        <h3>
                            Plataformas
                            {hayFiltros && <button className="limpiar" onClick={() => setFiltros(SIN_FILTROS)}>Limpiar</button>}
                        </h3>
                        <Grupo titulo="Por dispositivo" color="azul" grupos={plataformas.dispositivos}
                            seleccionado={filtros.dispositivo} alElegir={elegir('dispositivo')} />
                        <Grupo titulo="Por distribución digital" color="verde" grupos={plataformas.distribuciones}
                            seleccionado={filtros.distribucion} alElegir={elegir('distribucion')} />
                        <Grupo titulo="Por servicios y nube" color="morado" grupos={plataformas.servicios}
                            seleccionado={filtros.servicio} alElegir={elegir('servicio')} />
                    </aside>

                    <section>
                        <p className="resumen">{filtrados.length} videojuego(s)</p>
                        {filtrados.length === 0 && <p>No hay videojuegos que coincidan.</p>}
                        <div className="catalogo">
                            {filtrados.map((juego) => (
                                <Videojuego key={juego.id} juego={juego} alAbrir={setAbierto} />
                            ))}
                        </div>
                    </section>
                </div>
            )}

            {abierto && <Detalle juego={abierto} alCerrar={() => setAbierto(null)} />}
        </main>
    );
}

export default Catalogo;
