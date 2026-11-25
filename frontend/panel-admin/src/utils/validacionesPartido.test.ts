import { describe, expect, it } from 'vitest';
import { validarFinalizacionPartido, validarPartidoParaJornada } from './validacionesPartido';

describe('validarFinalizacionPartido', () => {
  it('rechaza finalizar si falta el resultado de alguno de los equipos', () => {
    const error = validarFinalizacionPartido({
      golesLocal: 2,
      golesVisitante: null,
      resultadoCambiado: false,
    });

    expect(error?.mensaje).toContain('ambos equipos');
  });

  it('rechaza finalizar si hay cambios del marcador sin guardar', () => {
    const error = validarFinalizacionPartido({
      golesLocal: 2,
      golesVisitante: 1,
      resultadoCambiado: true,
    });

    expect(error?.mensaje).toContain('Guarda los cambios');
  });

  it('permite finalizar cuando el resultado está completo y guardado', () => {
    const error = validarFinalizacionPartido({
      golesLocal: 2,
      golesVisitante: 1,
      resultadoCambiado: false,
    });

    expect(error).toBeNull();
  });
});

describe('validarPartidoParaJornada', () => {
  it('rechaza una fecha anterior a la fecha de cierre', () => {
    const error = validarPartidoParaJornada({
      fechaHora: '2024-01-01T10:00:00.000Z',
      equipoLocalId: 1,
      equipoVisitanteId: 2,
      fechaCierreJornada: '2024-01-01T11:00:00.000Z',
      partidosDeLaJornada: [],
      partidoActualId: 10,
    });

    expect(error?.mensaje).toContain('fecha y hora');
  });

  it('rechaza equipos iguales', () => {
    const error = validarPartidoParaJornada({
      fechaHora: '2024-01-01T12:00:00.000Z',
      equipoLocalId: 1,
      equipoVisitanteId: 1,
      fechaCierreJornada: '2024-01-01T11:00:00.000Z',
      partidosDeLaJornada: [],
      partidoActualId: 10,
    });

    expect(error?.mensaje).toContain('mismo');
  });

  it('rechaza un equipo repetido en la jornada', () => {
    const error = validarPartidoParaJornada({
      fechaHora: '2024-01-01T12:00:00.000Z',
      equipoLocalId: 3,
      equipoVisitanteId: 4,
      fechaCierreJornada: '2024-01-01T11:00:00.000Z',
      partidosDeLaJornada: [{ id: 1, equipo_local_id: 3, equipo_visitante_id: 2 }],
      partidoActualId: 10,
    });

    expect(error?.mensaje).toContain('más de una vez');
  });
});
