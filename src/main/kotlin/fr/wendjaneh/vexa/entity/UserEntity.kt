package fr.wendjaneh.vexa.entity

import fr.wendjaneh.vexa.entity.enums.UserRole
import jakarta.persistence.Column
import jakarta.persistence.Entity
import jakarta.persistence.Id
import jakarta.persistence.Table
import org.hibernate.annotations.Immutable
import java.time.LocalDateTime

/**
 * Immutable JPA projection backed by the `v_user` database view.
 *
 * The underlying `roles` column is stored as a comma-separated string and is
 * exposed as parsed enum values through [roles].
 */
@Entity
@Immutable
@Table(name = "v_user")
class UserEntity (
    @Id
    @Column(name = "id")
    val id: Long? = null,

    @Column(name = "username", nullable = false)
    val username: String = "",

    @Column(name = "email", nullable = false)
    val email: String = "",

    @Column(name = "password_hash", nullable = false)
    val passwordHash: String = "",

    @Column(name = "roles", nullable = false)
    private val rolesString: String = "",

    @Column(name = "created_at", nullable = false)
    val createdAt: LocalDateTime? = null,

    @Column(name = "updated_at", nullable = false)
    val updatedAt: LocalDateTime? = null
) {
    /**
     * Roles parsed from the comma-separated role list returned by the view.
     */
    val roles: List<UserRole>
        get() = if (rolesString.isBlank()) emptyList()
                else rolesString.split(",").mapNotNull { UserRole.fromString(it) }
}
