import * as authService from './auth.service.js';
import { ApiError } from '../../common/utils/api-error.js';
import ApiResponse from '../../common/utils/api-response.js';
import type { Request, Response } from 'express';

export async function register(req: Request, res: Response) {
    const user = await authService.registerStaffMember(req.body);
    ApiResponse.created(res, 'User registered successfully', user);
}

export async function login(req: Request, res: Response) {
    const { email, password } = req.body;
    const result = await authService.loginWithEmailPassword(email, password);
    ApiResponse.ok(res, 'Login successful', result);
}

export async function getStaffMember(req: Request, res: Response) {
    const authenticatedRequest = req as Request & { user?: { id: string } };
    if (!authenticatedRequest.user) {
        throw ApiError.unauthorized('Authentication required');
    }
    const user = await authService.getStaffMembers(
        Number(authenticatedRequest.user.id),
    );
    if (!user) {
        throw ApiError.notFound('User not found');
    }
    ApiResponse.ok(res, 'Current user retrieved successfully', user);
}

export async function updateStaffMember(req: Request, res: Response) {
    const authenticatedRequest = req as Request & { user?: { id: string } };
    if (!authenticatedRequest.user) {
        throw ApiError.unauthorized('Authentication required');
    }
    const updatedUser = await authService.updateStaffMember(
        Number(authenticatedRequest.user.id),
        req.body,
    );
    ApiResponse.ok(res, 'User updated successfully', updatedUser);
}
