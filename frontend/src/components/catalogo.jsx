import Videojuego from './videojuego.jsx';
import '../styles/catalogo.css';
import { useState } from 'react';

function Catalogo() {
    const [busqueda, setBusqueda] = useState('');
    const [plataforma, setPlataforma] = useState('Todas');

    const videojuegos = [
        {
            id: 1,
            nombre: 'Elden Ring',
            plataforma: 'PC',
            precio: 39990,
            imagen: '/imagenes/EldenRing.png'
        },
        {
            id: 2,
            nombre: 'God of War',
            plataforma: 'PS5',
            precio: 49990,
            imagen: '/imagenes/GodOfWar.avif'
        },
        {
            id: 3,
            nombre: 'Minecraft',
            plataforma: 'PC',
            precio: 24990,
            imagen: '/imagenes/Minecraft.avif'
        }
    ];

    const videojuegosFiltrados = videojuegos.filter(juego =>
    juego.nombre.toLowerCase().includes(busqueda.toLowerCase()) &&
    (plataforma === 'Todas' || juego.plataforma === plataforma)
    );

    return (
        <main className="contenedor-catalogo">
            <h1>Catálogo de videojuegos</h1>
            <p className="descripcion">
                Explora nuestra colección de videojuegos.
            </p>
            <div className="filtros">
                <input
                    type="text"
                    placeholder="Buscar videojuego..."
                    value={busqueda}
                    onChange={e => setBusqueda(e.target.value)}
                />

                <select
                    value={plataforma}
                    onChange={e => setPlataforma(e.target.value)}
                >
                    <option value="Todas">Todas las plataformas</option>
                    <option value="PC">PC</option>
                    <option value="PS5">PS5</option>
                </select>

            </div>

            <div className="catalogo">
                {videojuegosFiltrados.map(juego => (
                    <Videojuego
                        key={juego.id}
                        nombre={juego.nombre}
                        plataforma={juego.plataforma}
                        precio={juego.precio}
                        imagen={juego.imagen}
                    />
                ))}
            </div>
        </main>
    );
}

export default Catalogo;