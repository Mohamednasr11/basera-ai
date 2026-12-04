"""
One-off migration script to reassign guest projects (owner_id="guest") to a target Firebase UID.
Usage:
    python scripts/migrate_guest_projects.py --target-uid <TARGET_FIREBASE_UID>
"""
import sys
import os
import argparse
from pathlib import Path

backend_dir = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(backend_dir))
os.chdir(str(backend_dir))

from app.db.database import SessionLocal
from app.db.models import Project


def migrate_guest_projects(target_uid: str):
    db = SessionLocal()
    try:
        guest_projects = db.query(Project).filter(Project.owner_id == "guest").all()
        count = len(guest_projects)
        print(f"Found {count} project(s) assigned to 'guest'.")

        if count == 0:
            print("No guest projects found to migrate.")
            return

        print(f"Reassigning {count} project(s) to target UID: '{target_uid}'...")
        for p in guest_projects:
            p.owner_id = target_uid

        db.commit()
        print(f"Successfully migrated {count} project(s) to UID: '{target_uid}'.")
    except Exception as exc:
        db.rollback()
        print(f"Migration error: {exc}")
    finally:
        db.close()


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Reassign guest projects to a target Firebase UID.")
    parser.add_argument("--target-uid", required=True, help="Target Firebase UID to assign projects to.")
    args = parser.parse_args()

    migrate_guest_projects(args.target_uid)
