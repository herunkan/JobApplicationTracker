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
    
def add_status_history(db:Session, application_id:int, status:ApplicationStatus) -> JobApplicationStatusHistory:
    history = JobApplicationStatusHistory(
        application_id = application_id,
        status = status
    )
    
    db.add(history)
    
    return history
    