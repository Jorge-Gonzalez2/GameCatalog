import '../styles/videojuego.css';

function Videojuego({ nombre, plataforma, precio, imagen }) {
    return (
        <div className="videojuego">

            <img src={imagen} alt={nombre} />

            <div className="informacion">
                <h2>{nombre}</h2>
                <p className="plataforma">{plataforma}</p>

                <p className="precio">
                    ${precio.toLocaleString('es-CL')}
                </p>
            </div>

        </div>
    );
}

export default Videojuego;