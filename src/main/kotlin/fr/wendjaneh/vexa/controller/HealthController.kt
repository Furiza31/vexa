package fr.wendjaneh.vexa.controller

/**
 * Controller for handling health check requests.
 */
class HealthController {

    /**
     * Checks the health of the application.
     * @return A string indicating the health status of the application.
     */
    fun health(): String {
        return "OK"
    }
}