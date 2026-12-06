import bcrypt from 'bcryptjs';
import jwt from 'jsonwebtoken';
import { desc, eq } from 'drizzle-orm';
import { db } from '../../db/index.js';
import { users } from '../../db/schema.js';
import ApiError from '../../common/utils/api-error.js';
import { generateToken } from '../../common/utils/jwt-utils.js';

type UserRole = typeof users.$inferSelect.role;

export interface JwtUserPayload {
    id: string;
    role: UserRole;
}

const publicUserFields = {
    id: users.id,
    fullName: users.fullName,
    email: users.email,
    role: users.role,
    fee: users.fee,
    specialization: users.specialization,
    createdAt: users.createdAt,
};

export async function loginWithEmailPassword(email: string, password: string) {
    const [user] = await db
        .select({
            id: users.id,
            fullName: users.fullName,
            email: users.email,
            passwordHash: users.passwordHash,
            role: users.role,
            fee: users.fee,
        })
        .from(users)
        .where(eq(users.email, email))
        .limit(1);

    if (!user) {
        throw ApiError.unauthorized('Invalid email or password');
    }

    const passwordMatches = await bcrypt.compare(password, user.passwordHash);
    if (!passwordMatches) {
        throw ApiError.unauthorized('Invalid email or password');
    }

    const payload: JwtUserPayload = {
        role: user.role,
        id: String(user.id),
    };

    const token = generateToken(payload);

    const res = {
        token,
        user: {
            id: user.id,
            fullName: user.fullName,
            email: user.email,
            role: user.role,
            fee: user.fee,
        },
    };
    return res;
}

export async function getStaffMembers(id?: number) {
    let user = db.select().from(users).where(eq(users.id, users.id));

    return user;
}

export async function registerStaffMember(input: {
    fullName: string;
    email: string;
    password: string;
    role: UserRole;
    consultationFee?: number | null;
    specialization?: string | null;
}) {
    const [existing] = await db
        .select({ id: users.id })
        .from(users)
        .where(eq(users.email, input.email))
        .limit(1);

    if (existing) {
        throw ApiError.conflict(
            'A staff account with this email already exists',
        );
    }

    const passwordHash = await bcrypt.hash(input.password, 10);
    const normalizedFee =
        input.role === 'Doctor' ? (input.consultationFee ?? 0) : null;
    const setSpecialization =
        input.role === 'Doctor' ? (input.specialization ?? null) : null;

    const [inserted] = await db
        .insert(users)
        .values({
            fullName: input.fullName,
            email: input.email,
            passwordHash,
            role: input.role,
            fee: normalizedFee === null ? null : String(normalizedFee),
            specialization: setSpecialization,
        })
        .$returningId();

    if (!inserted) {
        throw new Error('Failed to create staff member');
    }

    const { id } = inserted;

    const [created] = await db
        .select(publicUserFields)
        .from(users)
        .where(eq(users.id, id))
        .limit(1);

    return created;
}

export async function updateStaffMember(
    staffId: number,
    input: {
        fullName?: string;
        role?: UserRole;
        consultationFee?: number | null;
    },
) {
    const [current] = await db
        .select({
            id: users.id,
            role: users.role,
            consultationFee: users.fee,
        })
        .from(users)
        .where(eq(users.id, staffId))
        .limit(1);

    if (!current) {
        throw ApiError.notFound('Staff member not found');
    }

    const nextRole = input.role ?? current.role;
    let nextFee: number | null | undefined = input.consultationFee;

    if (nextRole !== 'Doctor') {
        nextFee = null;
    } else if (nextFee === undefined) {
        nextFee =
            current.consultationFee === null
                ? null
                : Number(current.consultationFee);
    }

    if (nextRole === 'Doctor' && nextFee === null) {
        throw ApiError.badRequest(
            'consultationFee is required for the Doctor role',
            [{ field: 'consultationFee', message: 'Required for Doctor role' }],
        );
    }

    await db
        .update(users)
        .set({
            ...(input.fullName !== undefined && { fullName: input.fullName }),
            role: nextRole,
            fee: nextFee === null ? null : String(nextFee),
        })
        .where(eq(users.id, staffId));

    const [updated] = await db
        .select(publicUserFields)
        .from(users)
        .where(eq(users.id, staffId))
        .limit(1);

    return updated;
}
