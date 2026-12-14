"""Exception hierarchy. Every error the tool raises on purpose derives from SchemaOpsError."""


class SchemaOpsError(Exception):
    """Base class for expected, user-facing failures."""


class ConfigError(SchemaOpsError):
    """Settings or inventory files are missing or invalid."""


class InvalidInputError(SchemaOpsError):
    """A value supplied by the operator failed validation."""


class MigrationNotFoundError(SchemaOpsError):
    """No migration matches the request in the chosen environment."""


class MigrationExistsError(SchemaOpsError):
    """The migration or promotion target already exists."""


class SqlSyntaxError(SchemaOpsError):
    """A migration file could not be tokenised."""


class PromotionError(SchemaOpsError):
    """A promotion request violates the promotion order."""


class GateError(SchemaOpsError):
    """A migration has not earned the right to run in this environment."""


class PreflightError(SchemaOpsError):
    """A safety check failed before any change was made."""


class ExecutionError(SchemaOpsError):
    """A statement or online schema change failed while running."""


class DriftError(SchemaOpsError):
    """A migration file changed after it was applied."""


class GovernanceError(SchemaOpsError):
    """A governance rule forbids this change or this run."""
