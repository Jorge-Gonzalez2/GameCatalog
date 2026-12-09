import '../styles/videojuego.css';
import { claseDisponibilidad } from '../utils';

const MAX_ETIQUETAS = 4;

function Videojuego({ juego, alAbrir }) {
    // Etiquetas separadas por eje: dispositivos (azul), tiendas (verde), servicios (morado)
    const etiquetas = [
        ...juego.dispositivos_detalle.map((x) => ({ id: `d${x.id}`, nombre: x.nombre, color: 'azul' })),
        ...juego.distribuciones_detalle.map((x) => ({ id: `t${x.id}`, nombre: x.nombre, color: 'verde' })),
        ...juego.servicios_detalle.map((x) => ({ id: `s${x.id}`, nombre: x.nombre, color: 'morado' })),
    ];
    const visibles = etiquetas.slice(0, MAX_ETIQUETAS);
    const extra = etiquetas.length - visibles.length;

    return (
        <div className="videojuego" onClick={() => alAbrir(juego)}>
            <div className="portada">
                <img src={juego.imagen} alt={juego.nombre} />
                <span className={`insignia ${claseDisponibilidad(juego.disponibilidad_detalle?.nombre)}`}>
                    {juego.disponibilidad_detalle?.nombre}
                </span>
            </div>

            <div className="informacion">
                <h2>{juego.nombre}</h2>
                <p className="descripcion-juego">{juego.descripcion}</p>

                <div className="etiquetas">
                    {visibles.map((e) => (
                        <span key={e.id} className={`etiqueta ${e.color}`}>{e.nombre}</span>
                    ))}
                    {extra > 0 && <span className="etiqueta mas">+{extra}</span>}
                </div>
            </div>
        </div>
    );
}

export default Videojuego;
