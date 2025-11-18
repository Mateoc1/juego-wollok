import wollok.game.*
import elementos.*
import direcciones.*

object juego {
    const islas = []
    
    method configurar() {
        // Configurar dimensiones del juego
        game.width(12)
        game.height(8)
        game.title("Juego del Pirata")
        
        // Crear islas normales
        const cantidadIslas = 3
        var i = 0
        while (i < cantidadIslas) {
            const isla = new Isla()
            islas.add(isla)
            game.addVisual(isla)
            i = i + 1
        }
        
        // Crear isla enemiga
        const islaEnemiga = new IslaEnemiga()
        islas.add(islaEnemiga)
        game.addVisual(islaEnemiga)
        
        // Inicializar pirata
        pirata.position = game.at(0, 0)
        game.addVisual(pirata)
        
        // Colocar tesoro en una isla aleatoria
        const indiceIslaConTesoro = 0.randomUpTo(islas.size() - 1).truncate(0)
        const islaConTesoro = islas.get(indiceIslaConTesoro)
        tesoro.inicializar(islaConTesoro)
        game.addVisual(tesoro)
        
        // Configurar teclas de movimiento y exploración
        keyboard.up().onPressDo({ pirata.mover(arriba) })
        keyboard.down().onPressDo({ pirata.mover(abajo) })
        keyboard.left().onPressDo({ pirata.mover(izquierda) })
        keyboard.right().onPressDo({ pirata.mover(derecha) })
        keyboard.e().onPressDo({ self.explorarIslaActual() })
    }
    
    method explorarIslaActual() {
        var i = 0
        while (i < islas.size()) {
            pirata.explorarIsla(islas.get(i))
            i = i + 1
        }
    }
}