import type { Response } from 'express';

export interface ApiResponseBody<T = unknown> {
    success: boolean;
    message: string;
    data: T | null;
}

class ApiResponse {
    static ok<T = unknown>(
        res: Response,
        message = 'Success',
        data: T | null = null,
    ): Response<ApiResponseBody<T>> {
        return res.status(200).json({
            success: true,
            message,
            data,
        });
    }

    static created<T = unknown>(
        res: Response,
        message = 'Created',
        data: T | null = null,
    ): Response<ApiResponseBody<T>> {
        return res.status(201).json({
            success: true,
            message,
            data,
        });
    }

    static noContent(res: Response): Response {
        return res.status(204).send();
    }
}

export default ApiResponse;
