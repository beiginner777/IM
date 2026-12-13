#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
清空客户端本地 SQLite 数据库的所有表数据（保留表结构）。

用法:
    python clear_local_data.py                 # 使用默认路径
    python clear_local_data.py <db路径>         # 指定数据库路径
"""
import os
import sys
import sqlite3

DEFAULT_DB = r"D:\QtFile\project\Instant_Messaging_System\LocalData\LocalData.db"


def clear_db(db_path: str) -> None:
    if not os.path.exists(db_path):
        print(f"[错误] 数据库不存在: {db_path}")
        sys.exit(1)

    conn = sqlite3.connect(db_path)
    cur = conn.cursor()

    # 先关闭外键约束，避免清表时被外键依赖顺序卡住
    cur.execute("PRAGMA foreign_keys = OFF")

    # 列出所有业务表（排除 sqlite_sequence 系统表）
    tables = [
        r[0]
        for r in cur.execute(
            "SELECT name FROM sqlite_master WHERE type='table' "
            "AND name != 'sqlite_sequence' ORDER BY name"
        )
    ]

    if not tables:
        print("没有可清空的表")
        conn.close()
        return

    print(f"数据库: {db_path}")
    print(f"共 {len(tables)} 张表，开始清空...\n")

    for t in tables:
        count = cur.execute(f'SELECT COUNT(*) FROM "{t}"').fetchone()[0]
        cur.execute(f'DELETE FROM "{t}"')
        print(f"  {t}: 清空 {count} 行")

    # 重置自增计数器
    cur.execute("DELETE FROM sqlite_sequence")

    conn.commit()

    # 回收磁盘空间
    cur.execute("VACUUM")

    conn.close()
    print("\n完成：所有表数据已清空，自增计数器已重置，空间已回收。")


if __name__ == "__main__":
    db = sys.argv[1] if len(sys.argv) > 1 else DEFAULT_DB
    clear_db(db)
