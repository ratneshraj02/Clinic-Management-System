import { Router } from 'express';
import * as authController from './auth.controller.js';
import { authenticate } from './auth.middleware.js';
import validate from '../../common/middleware/validate.middleware.js';
import LoginDto from './dto/login.dto.js';

const router = Router();

router.post(
    '/login',
    validate(LoginDto as unknown as Parameters<typeof validate>[0]),
    authController.login,
);
router.get('/me', authenticate, authController.getStaffMember);

export default router;
