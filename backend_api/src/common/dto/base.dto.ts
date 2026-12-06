import Z from 'zod';

export interface FieldError {
    field: string;
    message: string;
}

export type ValidationResult<T> =
    | { errors: null; value: T }
    | { errors: FieldError[]; value: null };

class BaseDto {
    static schema: Z.ZodObject<any> = Z.object({});

    static objectId = Z.string().length(24, {
        message: 'must be a valid ObjectId',
    });

    static validate<T = Record<string, unknown>>(
        data: unknown,
        options = {},
    ): ValidationResult<T> {
        const result = this.schema.safeParse(data, options);

        if (!result.success) {
            const errors: FieldError[] = result.error.issues.map((issue) => ({
                field: issue.path.join('.'),
                message: issue.message.replace(/"/g, ''),
            }));

            return { errors, value: null };
        }

        return { errors: null, value: result.data as T };
    }
}

export default BaseDto;
