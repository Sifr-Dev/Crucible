package dev.sifr.crucible;

/** An expected, actionable user or build error (no stack trace in normal CLI output). */
public final class CrucibleException extends Exception {
    public CrucibleException(String message) {
        super(message);
    }

    public CrucibleException(String message, Throwable cause) {
        super(message, cause);
    }
}
