package fr.wendjaneh.vexa

import org.springframework.boot.autoconfigure.SpringBootApplication
import org.springframework.boot.runApplication

@SpringBootApplication
class VexaApplication

fun main(args: Array<String>) {
    runApplication<VexaApplication>(*args)
}
