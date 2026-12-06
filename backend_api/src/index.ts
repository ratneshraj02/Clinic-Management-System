import http from 'node:http';
import dotenv from 'dotenv';
import { createApplication } from './app/index.js';

dotenv.config();

async function main() {
    try {
        const app = createApplication();
        const sever = http.createServer(app);
        const PORT = Number(process.env.PORT) || 4000;

        sever.listen(PORT, '0.0.0.0', () => {
            console.log(`Sever is listening on PORT ${PORT}`);
        });
    } catch (error) {
        console.log(`Error staring http sever`);
        process.exit(1);
    }
}

main();
