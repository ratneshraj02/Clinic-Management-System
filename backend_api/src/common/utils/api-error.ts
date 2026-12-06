export class ApiError extends Error {
    public readonly statusCode: number;
    public readonly isOperational: boolean;
    public readonly details?: unknown;

    constructor(
        statusCode: number,
        message: string,
        isOperational = true,
        details?: unknown,
    ) {
        super(message);
        this.name = new.target.name;
        this.statusCode = statusCode;
        this.isOperational = isOperational;
        this.details = details;

        Object.setPrototypeOf(this, new.target.prototype);

        if (Error.captureStackTrace) {
            Error.captureStackTrace(this, new.target);
        }
    }

    static badRequest(message = 'Bad Request', details?: unknown) {
        return new ApiError(400, message, true, details);
    }

    static unauthorized(message = 'Unauthorized', details?: unknown) {
        return new ApiError(401, message, true, details);
    }

    static forbidden(message = 'Forbidden', details?: unknown) {
        return new ApiError(403, message, true, details);
    }

    static notFound(message = 'Not Found', details?: unknown) {
        return new ApiError(404, message, true, details);
    }

    static conflict(message = 'Conflict', details?: unknown) {
        return new ApiError(409, message, true, details);
    }

    static internal(message = 'Internal Server Error', details?: unknown) {
        return new ApiError(500, message, false, details);
    }
}

export default ApiError;
