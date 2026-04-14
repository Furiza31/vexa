package fr.wendjaneh.vexa.service

/**
 * Defines user management operations exposed by the application layer.
 */
interface UserService {
    /**
     * Creates a new user.
     *
     * @param username username to assign to the user
     * @param email email address to assign to the user
     * @param password raw or already transformed password payload accepted by the service
     * @return identifier of the created user
     */
    fun create(username: String, email: String, password: String): Long

    /**
     * Updates an existing user.
     *
     * @param userId identifier of the user to update
     * @param username new username
     * @param email new email address
     * @param password new raw or transformed password payload
     */
    fun update(userId: Long, username: String, email: String, password: String)

    /**
     * Deletes an existing user.
     *
     * @param userId identifier of the user to delete
     */
    fun delete(userId: Long)

    /**
     * Assigns a role to an existing user.
     *
     * @param userId identifier of the target user
     * @param roleName name of the role to assign
     */
    fun assignRole(userId: Long, roleName: String)

    /**
     * Revokes a role from an existing user.
     *
     * @param userId identifier of the target user
     * @param roleName name of the role to revoke
     */
    fun revokeRole(userId: Long, roleName: String)
}
