package fr.wendjaneh.vexa.entity.enums

/**
 * Enumerates the roles that can be assigned to a user.
 */
enum class UserRole {
    /** Standard role assigned to a regular user. */
    USER,

    /** Elevated role assigned to administrators. */
    ADMIN;

    companion object {
        /**
         * Resolves a role name while ignoring case and surrounding whitespace.
         *
         * @param role raw role name
         * @return matching enum value, or `null` if no role matches
         */
        fun fromString(role: String): UserRole? {
            return entries.find { it.name.equals(role.trim(), ignoreCase = true) }
        }
    }
}
