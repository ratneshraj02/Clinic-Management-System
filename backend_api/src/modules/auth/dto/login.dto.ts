import { z } from 'zod';
import BaseDto from '../../../common/dto/base.dto.js';

class LoginDto extends BaseDto {
    static schema = z.object({
    email: z.string().email('Please provide a valid email address'),
    password: z.string().min(1, 'Password is required'),
});
}

export default LoginDto;
