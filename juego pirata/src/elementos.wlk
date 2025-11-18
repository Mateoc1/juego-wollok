import wollok.game.*

// Registro global de enemigos para evitar dependencias circulares
object enemigoManager {
    var enemigos = []

    method register(e) { 
        enemigos.add(e) 
    }
    
    method unregister(e) { 
        enemigos.remove(e) 
    }

    method enemigosCercanos(pos, rango) {
        var resultado = []
        var i = 0
        while (i < enemigos.size()) {
            var e = enemigos.get(i)
            if (e.estaVivo() && e.position().distance(pos) <= rango) {
                resultado.add(e)
            }
            i = i + 1
        }
        return resultado
    }
}

// Estado del barco del pirata
object barco {
    var estado = 100
    const deterioroPorMovimiento = 0.5
    
    method estado() = estado
    
    method actualizar() {
        estado = (estado - deterioroPorMovimiento).max(0)
    }
    
    method necesitaReparacion() {
        return estado < 70
    }

    method reparar(cantidad) {
        estado = (estado + cantidad).min(100)
    }
    
    method puedeNavegar() {
        return estado > 0
    }
}

// Objeto pirata principal
object pirata {
    var vida = 100
    var balas = 10
    var agua = 100
    var comida = 100
    var property position
    var oro = 0

    method disparar() {
        const puedoDisparar = balas > 0
        if (puedoDisparar) {
            balas = balas - 1
        }
        return puedoDisparar
    }

    method recibirDano(danio) {
        vida = (vida - danio).max(0)
    }

    method estaVivo() {
        return vida > 0
    }

    method agarrarRecursos(tipoRecurso, cantidad) {
        if (tipoRecurso == "agua") {
            agua = (agua + cantidad).min(100)
        } else if (tipoRecurso == "comida") {
            comida = (comida + cantidad).min(100)
        } else if (tipoRecurso == "balas") {
            balas = balas + cantidad
        } else if (tipoRecurso == "madera") {
            self.repararBarco(cantidad)
        }
    }
    
    method repararBarco(cantidad) {
        if (barco.necesitaReparacion()) {
            barco.reparar(cantidad)
        }
    }
    
    method reponer() {
        if (agua <= 30) {
            self.agarrarRecursos("agua", 50)
        }
        if (comida <= 30) {
            self.agarrarRecursos("comida", 50)
        }
        if (barco.necesitaReparacion()) {
            self.agarrarRecursos("madera", 30)
        }
    }

    method vida() = vida
    method balas() = balas
    method agua() = agua
    method comida() = comida
    method oro() = oro
    
    method explorarIsla(isla) {
        if (isla.position() == self.position()) {
            if (isla.tieneRecursos()) {
                const recursosEncontrados = isla.darRecursos()
                var j = 0
                while (j < recursosEncontrados.size()) {
                    var recurso = recursosEncontrados.get(j)
                    self.agarrarRecursos(recurso.tipo(), recurso.cantidad())
                    j = j + 1
                }
            }
            
            if (tesoro.position() == isla.position() && !tesoro.fueEncontrado()) {
                oro = oro + tesoro.recolectar()
            }
        }
    }
    
    method mover(direccion) {
        const nuevaPos = direccion.siguientePosicion(position)
        if (game.getObjectsIn(nuevaPos).isEmpty()) {
            position = nuevaPos
            barco.actualizar()
        }
    }
    
    method dispararEnemigos(rango, danio) {
        var rangoReal = rango
        var danioReal = danio
        if (rangoReal == null) { rangoReal = 3 }
        if (danioReal == null) { danioReal = 30 }

        if (balas <= 0) {
            return false
        }

        const lista = enemigoManager.enemigosCercanos(position, rangoReal)
        if (lista.isEmpty()) {
            return false
        }

        const objetivo = lista.get(0)
        balas = balas - 1

        objetivo.recibirDano(danioReal)

        const disparo = new Disparo()
        disparo.position = objetivo.position()
        game.addVisual(disparo)

        if (!objetivo.estaVivo()) {
            game.removeVisual(objetivo)
            enemigoManager.unregister(objetivo)
            game.removeVisual(disparo)
        }

        return true
    }

    method image() = "pirata.png"
}

// Objeto tesoro
object tesoro {
    var property position
    var fueEncontrado = false
    const valor = 100
    
    method inicializar(isla) {
        position = isla.position()
        fueEncontrado = false
    }
    
    method fueEncontrado() = fueEncontrado
    
    method recolectar() {
        if (!fueEncontrado) {
            fueEncontrado = true
            return valor
        }
        return 0
    }
    
    method image() = "tesoro.png"
}

// Clase para enemigos indios
class Indio {
    var property position
    var vida = 50
    const danio = 15
    
    method initialize() {
        enemigoManager.register(self)
    }
    
    method disparar(objetivo) {
        const puedeDisparar = self.estaEnRango(objetivo) && vida > 25
        if (puedeDisparar) {
            objetivo.recibirDano(danio)
        }
        return puedeDisparar
    }
    
    method estaEnRango(objetivo) {
        return position.distance(objetivo.position()) <= 2
    }
    
    method recibirDano(cantidad) {
        vida = (vida - cantidad).max(0)
        if (!estaVivo()) {
            enemigoManager.unregister(self)
            game.removeVisual(self)
        }
    }
    
    method estaVivo() = vida > 0
    
    method image() = "indio.png"
}

// Clase para visualizar disparos
class Disparo {
    var property position
    
    method image() = "disparo.png"
}
