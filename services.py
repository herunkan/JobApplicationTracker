from sqlalchemy.orm import Session
from sqlalchemy import select
from models import JobApplication, JobApplicationStatusHistory
from enums import ApplicationStatus


def get_application_by_id(application_id:int, db: Session) -> JobApplication|None:
    result = db.execute(
        select(JobApplication).where(
            JobApplication.id == application_id
        )
    )
    
    job = result.scalar_one_or_none()
    
    return job
    
def add_status_history(application_id:int, status:ApplicationStatus, db:Session) -> JobApplicationStatusHistory:
    history = JobApplicationStatusHistory(
        application_id = application_id,
        status = status
    )
    
    db.add(history)
    
    return history

def get_status_history(application_id:int, db: Session) -> list[JobApplicationStatusHistory]:
    result = db.execute(
        select(JobApplicationStatusHistory).where(
            JobApplicationStatusHistory.application_id == application_id
        ).order_by(
            JobApplicationStatusHistory.changed_at
            )
    )

    history = result.scalars().all()
    
    return history
