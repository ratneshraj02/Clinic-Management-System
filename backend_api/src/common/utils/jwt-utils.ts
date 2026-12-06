import jwt from 'jsonwebtoken';
import 'dotenv/config';

type ExpiresIn = NonNullable<jwt.SignOptions['expiresIn']>;

export function generateToken(payload: object): string {
    
    const expiresIn = (process.env.JWT_EXPIRES_IN || '2h') as ExpiresIn;

    return jwt.sign(payload, process.env.JWT_SECRET!, {
        expiresIn,
    });
}

export function verifyToken(token: string): jwt.JwtPayload | null {
    try {
        const decoded = jwt.verify(token, process.env.JWT_SECRET!);
        return typeof decoded === 'object' ? decoded : null;
    } catch (error) {
        console.error('Token verification failed:', error);
        return null;
    }
}
