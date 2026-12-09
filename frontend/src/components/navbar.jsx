import '../styles/navbar.css';

function Navbar({ vista, setVista, sesion, salir }) {
    const ir = (v) => (e) => {
        e.preventDefault();
        setVista(v);
    };

    return (
        <nav className="navbar">
            <h2>GameCatalog</h2>

            <div className="nav-links">
                <a href="#" className={vista === 'inicio' ? 'activo' : ''} onClick={ir('inicio')}>Inicio</a>
                {sesion?.is_staff && (
                    <a href="#" className={vista === 'admin' ? 'activo' : ''} onClick={ir('admin')}>Administración</a>
                )}
                {sesion ? (
                    <>
                        <span className="usuario">👤 {sesion.username}</span>
                        <a href="#" onClick={(e) => { e.preventDefault(); salir(); }}>Cerrar sesión</a>
                    </>
                ) : (
                    <a href="#" className={vista === 'login' ? 'activo' : ''} onClick={ir('login')}>Iniciar sesión</a>
                )}
            </div>
        </nav>
    );
}

export default Navbar;
