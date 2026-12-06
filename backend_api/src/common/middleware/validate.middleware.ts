import type { NextFunction, Request, Response } from 'express';
import ApiError from '../utils/api-error.js';

interface ValidationResult<T> {
    value: T;
    errors?: FieldError[];
}

interface FieldError {
    field: string;
    message: string;
}

interface DtoClass<T> {
    validate(data: unknown): { value: T; errors?: FieldError[] };
}

const validate = <T>(dtoClass: DtoClass<T>) => {
    return (req: Request, res: Response, next: NextFunction): void => {
        const { value, errors } = dtoClass.validate(req.body ?? {});
        if (errors) {
            const message = errors.map((e) => `${e.field}: ${e.message}`).join('; ');
            throw ApiError.badRequest(message);
        }
        req.body = value;
        next();
    };
};

export default validate;
