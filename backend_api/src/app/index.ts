import express from 'express';
import type { Express, Request, Response, NextFunction } from 'express';
import cors from 'cors';

import authRouter from '../modules/auth/auth.route.js';
import clinicRouter from '../modules/cms/routers/clinic.routes.js';

import ApiError from '../common/utils/api-error.js';

export function createApplication(): Express {
    const app = express();

    // Middleware
    app.use(cors());

    app.use(express.json());

    app.use(
        express.urlencoded({
            extended: true,
        }),
    );

    
    
    

    // Routes
    app.use('/api/auth', authRouter);
    app.use('/api', clinicRouter);

    // Health Check
    app.get('/health', (req, res) => {
        res.status(200).json({
            success: true,
            message: 'Clinic API server is running',
        });
    });

    // 404 Handler
    app.use((req, res, next) => {
        next(ApiError.notFound(`Route ${req.originalUrl} not found`));
    });

    // Global Error Handler
    app.use((err: Error, req: Request, res: Response, next: NextFunction) => {
        const statusCode =
            (err as any).statusCode || (err as any).status || 500;

        if (statusCode >= 500) {
            console.error(err);
        }

        if (res.headersSent) {
            return next(err);
        }

        res.status(statusCode).json({
            success: false,
            message: (err as any).isOperational
                ? err.message
                : 'Internal server error',
        });
    });

    return app;
}
