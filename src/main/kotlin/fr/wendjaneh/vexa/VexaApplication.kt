package fr.wendjaneh.vexa

import org.springframework.boot.autoconfigure.SpringBootApplication
import org.springframework.boot.runApplication

/**
 * Entry point for the Vexa Spring Boot application.
 */
@SpringBootApplication
class VexaApplication

/**
 * Starts the Spring Boot application with the provided command-line arguments.
 *
 * @param args startup arguments passed to the application
 */
fun main(args: Array<String>) {
    runApplication<VexaApplication>(*args)
}
