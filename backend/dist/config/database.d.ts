import { Pool } from 'pg';
export declare const pool: Pool;
export declare const testConnection: () => Promise<boolean>;
export declare const connectDatabase: (retries?: number) => Promise<void>;
export declare const closePool: () => Promise<void>;
//# sourceMappingURL=database.d.ts.map