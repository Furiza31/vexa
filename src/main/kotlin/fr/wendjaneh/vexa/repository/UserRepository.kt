package fr.wendjaneh.vexa.repository

import fr.wendjaneh.vexa.entity.UserEntity
import fr.wendjaneh.vexa.repository.procedural.CreateUserResult
import fr.wendjaneh.vexa.repository.procedural.ProcedureResponse
import fr.wendjaneh.vexa.repository.procedural.SimpleStatusResult
import org.springframework.data.jpa.repository.JpaRepository
import org.springframework.data.jpa.repository.query.Procedure
import org.springframework.data.repository.query.Param
import org.springframework.stereotype.Repository

/**
 * Repository exposing read access to [UserEntity] projections and write access
 * through user-related stored procedures.
 */
@Repository
interface UserRepository : JpaRepository<UserEntity, Long> {

    /**
     * Calls the `app_create_user` stored procedure.
     *
     * Returned status codes:
     * - [ProcedureResponse.OK] when the user is created successfully
     * - [ProcedureResponse.VALIDATION_ERROR] when one or more fields are invalid
     * - [ProcedureResponse.CONFLICT] when the username or email already exists
     * - [ProcedureResponse.INTERNAL_ERROR] when the procedure fails unexpectedly
     *
     * @param username username to create
     * @param email email address to create
     * @param passwordHash password hash passed to the procedure
     * @return procedure response containing the creation status and the created identifier on success
     */
    @Procedure(procedureName = "app_create_user")
    fun createUser(
        @Param("p_username") username: String,
        @Param("p_email") email: String,
        @Param("p_password_hash") passwordHash: String
    ): CreateUserResult

    /**
     * Calls the `app_update_user` stored procedure.
     *
     * Returned status codes:
     * - [ProcedureResponse.OK] when the user is updated successfully
     * - [ProcedureResponse.VALIDATION_ERROR] when one or more fields are invalid
     * - [ProcedureResponse.CONFLICT] when the new username or email conflicts with another user
     * - [ProcedureResponse.NOT_FOUND] when the target user does not exist
     * - [ProcedureResponse.INTERNAL_ERROR] when the procedure fails unexpectedly
     *
     * @param userId identifier of the user to update
     * @param username new username
     * @param email new email address
     * @param passwordHash new password hash
     * @return procedure response containing the execution status
     */
    @Procedure(procedureName = "app_update_user")
    fun updateUser(
        @Param("p_user_id") userId: Long,
        @Param("p_username") username: String,
        @Param("p_email") email: String,
        @Param("p_password_hash") passwordHash: String
    ): SimpleStatusResult

    /**
     * Calls the `app_delete_user` stored procedure.
     *
     * Returned status codes:
     * - [ProcedureResponse.OK] when the user is deleted successfully
     * - [ProcedureResponse.VALIDATION_ERROR] when the identifier is invalid
     * - [ProcedureResponse.NOT_FOUND] when the target user does not exist
     * - [ProcedureResponse.INTERNAL_ERROR] when the procedure fails unexpectedly
     *
     * @param userId identifier of the user to delete
     * @return procedure response containing the execution status
     */
    @Procedure(procedureName = "app_delete_user")
    fun deleteUser(@Param("p_user_id") userId: Long): SimpleStatusResult

    /**
     * Calls the `app_add_role_to_user` stored procedure.
     *
     * Returned status codes:
     * - [ProcedureResponse.OK] when the role is assigned successfully
     * - [ProcedureResponse.VALIDATION_ERROR] when the input is invalid
     * - [ProcedureResponse.CONFLICT] when the role is already assigned
     * - [ProcedureResponse.NOT_FOUND] when the user or role does not exist
     * - [ProcedureResponse.INTERNAL_ERROR] when the procedure fails unexpectedly
     *
     * @param userId identifier of the target user
     * @param roleName name of the role to assign
     * @return procedure response containing the execution status
     */
    @Procedure(procedureName = "app_add_role_to_user")
    fun assignRoleToUser(
        @Param("p_user_id") userId: Long,
        @Param("p_role_name") roleName: String
    ): SimpleStatusResult

    /**
     * Calls the `app_remove_role_from_user` stored procedure.
     *
     * Returned status codes:
     * - [ProcedureResponse.OK] when the role is revoked successfully
     * - [ProcedureResponse.VALIDATION_ERROR] when the input is invalid
     * - [ProcedureResponse.NOT_FOUND] when the user or role assignment does not exist
     * - [ProcedureResponse.INTERNAL_ERROR] when the procedure fails unexpectedly
     *
     * @param userId identifier of the target user
     * @param roleName name of the role to revoke
     * @return procedure response containing the execution status
     */
    @Procedure(procedureName = "app_remove_role_from_user")
    fun revokeRoleFromUser(
        @Param("p_user_id") userId: Long,
        @Param("p_role_name") roleName: String
    ): SimpleStatusResult
}
