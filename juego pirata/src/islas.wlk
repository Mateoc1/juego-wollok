import wollok.game.*
import elementos.*

class Isla {
    var property position
    var tieneRecursos = false
    const recursos = #{}
    
    method initialize() {
        position = game.at(
            (0..game.width()-1).anyOne(),
            (0..game.height()-1).anyOne()
        )
        tieneRecursos = 0.randomUpTo(2).roundUp() > 1
        if (tieneRecursos) {
            self.generarRecursos()
        }
    }


    method generarRecursos() {
        const recursosDisponibles = ["agua", "comida", "madera", "balas"]
        const cantidadRecursos = 1.randomUpTo(4).roundUp()
        var k = 0
        while (k < cantidadRecursos) {
            var r = new Recurso()
            r.tipo = recursosDisponibles.anyOne()
            r.cantidad = 10.randomUpTo(50).roundUp()
            recursos.add(r)
            k = k + 1
        }
    }
    
    method darRecursos() {
        const recursosActuales = recursos.asList()
        recursos.clear()
        return recursosActuales
    }
    
    method tieneRecursos() = !recursos.isEmpty()
    
    method image() = if (tieneRecursos) "isla-recursos.png" else "isla.png"
    
    method isEnemiga() = false
}

class Recurso {
    var property tipo
    var property cantidad
}

class IslaEnemiga inherits Isla {
    const enemigos = #{}
    const cantidadEnemigos = 3
    
    override method initialize() {
        super()
        self.generarEnemigos()
    }
    
    method generarEnemigos() {
        var m = 0
        while (m < cantidadEnemigos) {
            var posicionEnemigo = game.at(
                position.x() + (-1..1).anyOne(),
                position.y() + (-1..1).anyOne()
            )
            var enemigo = new Indio()
            enemigo.position = posicionEnemigo
            enemigos.add(enemigo)
            game.addVisual(enemigo)
            m = m + 1
        }
    }
    
    override method image() = "isla-enemiga.png"
    
    override method isEnemiga() = true
}


