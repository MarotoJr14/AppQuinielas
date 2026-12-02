from typing import Any

from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session

from app.api.v1.deps import get_current_user_id
from app.db.deps import get_db
from app.schemas.apuesta import ApuestaCreate, ApuestaRead, ApuestaReadDetalle, ApuestaUsuarioElige8Update, RankingFila
from app.services.apuesta_service import apuesta_service
from app.models.enums import EstadoJornadaEnum

router = APIRouter(prefix="/apuestas", tags=["Apuestas (quinielas)"])


@router.post("", response_model=ApuestaRead, status_code=status.HTTP_201_CREATED)
def crear_apuesta(datos: ApuestaCreate, usuario_id: int = Depends(get_current_user_id), db: Session = Depends(get_db)):
    return apuesta_service.crear(db, usuario_id, datos)


@router.get("/grupo/{grupo_id}/en-cola", response_model=list[ApuestaRead])
def listar_cola(grupo_id: int, db: Session = Depends(get_db)):
    return apuesta_service.listar_cola_grupo(db, grupo_id)


@router.get("/grupo/{grupo_id}/historial", response_model=list[ApuestaRead])
def listar_historial(
    grupo_id: int,
    estado_jornada: str | None = None,
    skip: int = 0,
    limit: int | None = None,
    db: Session = Depends(get_db),
):
    estado = None
    if estado_jornada is not None:
        try:
            estado = EstadoJornadaEnum(estado_jornada)
        except ValueError:
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Estado de jornada no válido.")
    return apuesta_service.listar_historial_grupo(db, grupo_id, estado, skip, limit)


@router.get("/grupo/{grupo_id}/en-curso", response_model=list[ApuestaRead])
def listar_en_curso(grupo_id: int, db: Session = Depends(get_db)):
    return apuesta_service.listar_en_curso_grupo(db, grupo_id)


@router.get("/grupo/{grupo_id}/finalizadas", response_model=list[ApuestaRead])
def listar_finalizadas(grupo_id: int, skip: int = 0, limit: int = 10, db: Session = Depends(get_db)):
    return apuesta_service.listar_finalizadas_grupo(db, grupo_id, skip, limit)


@router.get("/{apuesta_id}", response_model=ApuestaRead)
def obtener_apuesta(apuesta_id: int, db: Session = Depends(get_db)):
    return apuesta_service.obtener(db, apuesta_id)


@router.get("/{apuesta_id}/detalle", response_model=ApuestaReadDetalle)
def obtener_detalle_apuesta(apuesta_id: int, db: Session = Depends(get_db)) -> Any:
    return apuesta_service.obtener_detalle(db, apuesta_id)


@router.get("/{apuesta_id}/ranking", response_model=list[RankingFila])
def obtener_ranking(apuesta_id: int, db: Session = Depends(get_db)):
    return apuesta_service.ranking(db, apuesta_id)


@router.post("/{apuesta_id}/recalcular", response_model=ApuestaRead)
def recalcular_precio_beneficio(apuesta_id: int, db: Session = Depends(get_db)):
    return apuesta_service.actualizar_precio_y_beneficio(db, apuesta_id)


@router.post("/{apuesta_id}/cerrar", response_model=ApuestaRead)
def cerrar_apuesta(apuesta_id: int, usuario_id: int = Depends(get_current_user_id), db: Session = Depends(get_db)):
    return apuesta_service.cerrar(db, usuario_id, apuesta_id)


@router.patch("/{apuesta_id}/usuario-elige8", response_model=ApuestaRead)
def cambiar_usuario_elige8(
    apuesta_id: int,
    datos: ApuestaUsuarioElige8Update,
    usuario_id: int = Depends(get_current_user_id),
    db: Session = Depends(get_db),
):
    return apuesta_service.cambiar_usuario_elige8(db, usuario_id, apuesta_id, datos.usuario_elige8_id)


@router.delete("/{apuesta_id}", status_code=status.HTTP_204_NO_CONTENT)
def eliminar_apuesta(apuesta_id: int, usuario_id: int = Depends(get_current_user_id), db: Session = Depends(get_db)):
    apuesta_service.eliminar(db, usuario_id, apuesta_id)
