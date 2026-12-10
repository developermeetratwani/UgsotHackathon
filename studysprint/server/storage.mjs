import fs from 'node:fs/promises';
import path from 'node:path';
import { MongoClient } from 'mongodb';

/**
 * Dual persistence adapter: uses MongoDB when MONGODB_URI is configured,
 * and falls back cleanly to an atomic JSON file store for zero-config local/judge runs.
 */
export class WorkspaceStore {
  constructor(dataDir) {
    this.dataDir = dataDir;
    this.filePath = path.join(dataDir, 'store.json');
    this.mongoClient = null;
    this.db = null;
    this.engineName = 'Local JSON Store';
    this.memory = { workspaces: {}, shares: {}, focusStatus: {}, groups: {}, users: {} };
    this._writeQueue = Promise.resolve();
  }

  async init(mongoUri) {
    if (mongoUri && mongoUri.trim().length > 0) {
      try {
        this.mongoClient = new MongoClient(mongoUri.trim(), {
          serverSelectionTimeoutMS: 4000,
        });
        await this.mongoClient.connect();
        this.db = this.mongoClient.db('studysprint');
        this.engineName = 'MongoDB';
        return;
      } catch (err) {
        console.warn('[StudySprint] MongoDB unavailable, falling back to Local JSON Store:', err.message);
        this.mongoClient = null;
        this.db = null;
      }
    }

    await fs.mkdir(this.dataDir, { recursive: true });
    try {
      const raw = await fs.readFile(this.filePath, 'utf8');
      const parsed = JSON.parse(raw);
      if (parsed && typeof parsed === 'object') {
        this.memory = {
          workspaces: parsed.workspaces || {},
          shares: parsed.shares || {},
          focusStatus: parsed.focusStatus || {},
          groups: parsed.groups || {},
          users: parsed.users || {},
        };
      }
    } catch {
      await this._flushFile();
    }
  }

  async _flushFile() {
    this._writeQueue = this._writeQueue.then(async () => {
      await fs.mkdir(this.dataDir, { recursive: true });
      const tmp = `${this.filePath}.tmp`;
      await fs.writeFile(tmp, JSON.stringify(this.memory, null, 2), 'utf8');
      await fs.rename(tmp, this.filePath);
    });
    return this._writeQueue;
  }

  async getWorkspace(workspaceId) {
    if (this.db) {
      const doc = await this.db.collection('workspaces').findOne({ workspaceId });
      return doc ? doc.data : null;
    }
    return this.memory.workspaces[workspaceId] || null;
  }

  async saveWorkspace(workspaceId, data) {
    if (this.db) {
      await this.db.collection('workspaces').updateOne(
        { workspaceId },
        { $set: { workspaceId, data, updatedAt: new Date() } },
        { upsert: true },
      );
      return data;
    }
    this.memory.workspaces[workspaceId] = data;
    await this._flushFile();
    return data;
  }

  async saveShare(shareId, payload) {
    if (this.db) {
      await this.db.collection('shares').insertOne({ shareId, ...payload });
      return;
    }
    this.memory.shares[shareId] = payload;
    await this._flushFile();
  }

  async getShare(shareId) {
    if (this.db) {
      return await this.db.collection('shares').findOne({ shareId });
    }
    return this.memory.shares[shareId] || null;
  }

  async setFocusStatus(workspaceId, status) {
    if (this.db) {
      await this.db.collection('focus_status').updateOne(
        { workspaceId },
        { $set: { workspaceId, ...status, updatedAt: new Date() } },
        { upsert: true },
      );
      return;
    }
    this.memory.focusStatus[workspaceId] = status;
    await this._flushFile();
  }

  async getFocusStatus(workspaceId) {
    if (this.db) {
      return await this.db.collection('focus_status').findOne({ workspaceId });
    }
    return (
      this.memory.focusStatus[workspaceId] || {
        active: false,
        subject: '',
        blockedDomains: [],
        blockShorts: true,
      }
    );
  }

  async getGroup(code) {
    const key = String(code || '').trim().toUpperCase();
    if (this.db) {
      return await this.db.collection('groups').findOne({ code: key });
    }
    return this.memory.groups[key] || null;
  }

  async saveGroup(group) {
    const key = String(group.code || '').trim().toUpperCase();
    const record = { ...group, code: key };
    if (this.db) {
      await this.db.collection('groups').updateOne(
        { code: key },
        { $set: record },
        { upsert: true },
      );
      return record;
    }
    this.memory.groups[key] = record;
    await this._flushFile();
    return record;
  }

  async getUserByEmail(email) {
    const key = String(email || '').trim().toLowerCase();
    if (!key) return null;
    if (this.db) {
      return await this.db.collection('users').findOne({ email: key });
    }
    return this.memory.users[key] || null;
  }

  async saveUser(user) {
    const key = String(user.email || '').trim().toLowerCase();
    const record = { ...user, email: key };
    if (this.db) {
      await this.db.collection('users').updateOne(
        { email: key },
        { $set: record },
        { upsert: true },
      );
      return record;
    }
    this.memory.users[key] = record;
    await this._flushFile();
    return record;
  }

  async close() {
    await this._writeQueue;
    if (this.mongoClient) {
      await this.mongoClient.close();
    }
  }
}
