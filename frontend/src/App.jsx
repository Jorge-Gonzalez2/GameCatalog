import { useState } from 'react';
import Navbar from './components/navbar';
import Catalogo from './components/catalogo';
import Login from './components/login';
import Administracion from './components/administracion';
import { obtenerSesion, cerrarSesion } from './api';

function App() {
    const [vista, setVista] = useState('inicio'); // inicio | login | admin
    const [sesion, setSesion] = useState(obtenerSesion());

    const salir = () => {
        cerrarSesion();
        setSesion(null);
        setVista('inicio');
    };

    const alIniciarSesion = () => {
        setSesion(obtenerSesion());
        setVista('inicio');
    };

    return (
        <div>
            <Navbar vista={vista} setVista={setVista} sesion={sesion} salir={salir} />
            {vista === 'inicio' && <Catalogo />}
            {vista === 'login' && <Login alIniciarSesion={alIniciarSesion} />}
            {vista === 'admin' && <Administracion sesion={sesion} />}
        </div>
    );
}

export default App;
