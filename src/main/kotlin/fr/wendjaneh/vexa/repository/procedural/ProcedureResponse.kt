package fr.wendjaneh.vexa.repository.procedural

/**
 * Base projection returned by stored procedures exposing a status code and a
 * human-readable status message.
 */
interface ProcedureResponse {
    /**
     * Returns the status code produced by the stored procedure.
     */
    fun getStatusCode(): Int

    /**
     * Returns the status message produced by the stored procedure.
     */
    fun getStatusMessage(): String

    companion object {
        /** Successful execution status code. */
        const val OK = 0

        /** Validation failure status code. */
        const val VALIDATION_ERROR = 400

        /** Missing resource status code. */
        const val NOT_FOUND = 404

        /** Conflict status code. */
        const val CONFLICT = 409

        /** Unexpected internal error status code. */
        const val INTERNAL_ERROR = 500
    }
}

/**
 * Procedure response that also exposes the identifier of a newly created user.
 */
interface CreateUserResult : ProcedureResponse {
    /**
     * Returns the identifier created by the procedure when the operation succeeds.
     */
    fun getUserId(): Long?
}

/**
 * Procedure response containing only status metadata.
 */
interface SimpleStatusResult : ProcedureResponse
