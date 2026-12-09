import { useState, useEffect } from 'react';
import Catalogo from './components/catalogo';
import Navbar from './components/Navbar';
function App() {
    const [mensaje, setMensaje] = useState('');

    useEffect(() => {
        fetch('http://127.0.0.1:8000/api/prueba/')
            .then(respuesta => respuesta.json())
            .then(datos => setMensaje(datos.mensaje))
            .catch(() => setMensaje('Error de conexión'));
    }, []);

    return (
        <div>
          <Navbar/>
          <Catalogo/>
        </div>
    );
}

export default App;