import { useEffect } from 'react';
import '../styles/detalle.css';
import '../styles/videojuego.css';
import { claseDisponibilidad } from '../utils';

function Bloque({ titulo, color, items }) {
    if (!items.length) return null;
    return (
        <div className="bloque">
            <h4><span className={`punto ${color}`}></span>{titulo}</h4>
            <div className="etiquetas">
                {items.map((x) => <span key={x.id} className={`etiqueta ${color}`}>{x.nombre}</span>)}
            </div>
        </div>
    );
}

function Detalle({ juego, alCerrar }) {
    // Cerrar con la tecla Escape
    useEffect(() => {
        const tecla = (e) => e.key === 'Escape' && alCerrar();
        window.addEventListener('keydown', tecla);
        return () => window.removeEventListener('keydown', tecla);
    }, [alCerrar]);

    const disp = juego.disponibilidad_detalle;

    return (
        <div className="fondo-modal" onClick={alCerrar}>
            <div className="modal" onClick={(e) => e.stopPropagation()}>
                <button className="cerrar" onClick={alCerrar} aria-label="Cerrar">✕</button>
                <img src={juego.imagen} alt={juego.nombre} />
                <div className="cuerpo">
                    <span className={`insignia ${claseDisponibilidad(disp?.nombre)}`} style={{ position: 'static' }}>
                        {disp?.nombre}
                    </span>
                    <h2>{juego.nombre}</h2>
                    <p className="def-disp">{disp?.descripcion}</p>
                    <p className="texto">{juego.descripcion}</p>

                    <Bloque titulo="Dispositivos" color="azul" items={juego.dispositivos_detalle} />
                    <Bloque titulo="Distribución digital" color="verde" items={juego.distribuciones_detalle} />
                    <Bloque titulo="Servicios y nube" color="morado" items={juego.servicios_detalle} />
                </div>
            </div>
        </div>
    );
}

export default Detalle;
