package fr.wendjaneh.vexa.service.implementation

import fr.wendjaneh.vexa.repository.UserRepository
import fr.wendjaneh.vexa.repository.procedural.ProcedureResponse
import fr.wendjaneh.vexa.service.UserService
import org.springframework.http.HttpStatus
import org.springframework.stereotype.Service
import org.springframework.transaction.annotation.Transactional
import org.springframework.web.server.ResponseStatusException

/**
 * Default [UserService] implementation.
 *
 * It delegates write operations to [UserRepository] stored procedures and
 * translates procedure status codes into HTTP-oriented exceptions.
 */
@Service
class UserServiceImpl(private val userRepository: UserRepository) : UserService {

    @Transactional
    override fun create(username: String, email: String, password: String): Long {
        val response = userRepository.createUser(username, email, password).requireSuccess()

        return response.getUserId()
            ?: throw IllegalStateException("The create user procedure did not return a user ID.")
    }

    @Transactional
    override fun update(userId: Long, username: String, email: String, password: String) {
        userRepository.updateUser(userId, username, email, password).requireSuccess()
    }

    @Transactional
    override fun delete(userId: Long) {
        userRepository.deleteUser(userId).requireSuccess()
    }

    @Transactional
    override fun assignRole(userId: Long, roleName: String) {
        userRepository.assignRoleToUser(userId, roleName).requireSuccess()
    }

    @Transactional
    override fun revokeRole(userId: Long, roleName: String) {
        userRepository.revokeRoleFromUser(userId, roleName).requireSuccess()
    }

    private fun <T : ProcedureResponse> T.requireSuccess(): T {
        val statusCode = getStatusCode()
        if (statusCode == ProcedureResponse.OK) {
            return this
        }

        val httpStatus = HttpStatus.resolve(statusCode) ?: HttpStatus.INTERNAL_SERVER_ERROR
        throw ResponseStatusException(httpStatus, getStatusMessage())
    }
}
