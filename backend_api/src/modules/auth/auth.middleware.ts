import ApiError from '../../common/utils/api-error.js';
import { type NextFunction, type Response, type Request } from 'express';
import { verifyToken } from '../../common/utils/jwt-utils.js';
import { users } from '../../db/schema.js';
import { db } from '../../db/index.js';
import { eq } from 'drizzle-orm';

declare global {
    namespace Express {
        interface Request {
            user?: typeof users.$inferSelect;
        }
    }
}

const authenticate = async (
    req: Request,
    res: Response,
    next: NextFunction,
) => {
    let token = req.header('Authorization')?.replace('Bearer ', '');

    if (!token) {
        throw ApiError.unauthorized('Not authenticated');
    }

    const decoded = verifyToken(token);
    if (!decoded) {
        throw ApiError.unauthorized('Invalid authentication token');
    }

    const [user] = await db
        .select()
        .from(users)
        .where(eq(users.id, decoded.id));

    if (!user) {
        throw ApiError.unauthorized('User no longer exist');
    }

    req.user = user;
    next();
};

const authorize = (...roles: (typeof users.$inferSelect)['role'][]) => {
    return (req: Request, res: Response, next: NextFunction) => {
        if (!req.user || !roles.includes(req.user.role)) {
            throw ApiError.forbidden(
                'You do not have permission to perform this action',
            );
        }
        next();
    };
};

export { authenticate, authorize };
