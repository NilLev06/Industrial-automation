PROGRAM main
  VAR
    xSensorPart : BOOL;
    xSensorDefect : BOOL;
    xEStop : BOOL;
    xStartBtn : BOOL;
    xStopBtn : BOOL;
    yConveyorMotor : BOOL;
    yEjectorCylinder : BOOL;
    iTotalParts : INT;
    iDefectParts : INT;
    iGoodParts : INT;
    eState : E_ConveyorState;
    tonEject : TON;
    tonTravelDelay : TON;
    tTravelTime : TIME := T#500MS;
    tEjectTime : TIME := T#800MS;
    rtrigPart : R_TRIG;
    rtrigDefect : R_TRIG;
  END_VAR

// --- E-Stop имеет высший приоритет ---
IF xEStop THEN
    eState := ST_STOPPED;
    yConveyorMotor := FALSE;
    yEjectorCylinder := FALSE;
END_IF
 
// --- Детекторы фронта датчиков (вызываются каждый цикл) ---
rtrigPart(CLK := xSensorPart);
rtrigDefect(CLK := xSensorDefect);
 
// --- Автомат состояний ---
CASE eState OF
 
    ST_IDLE:
        yConveyorMotor := FALSE;
        IF xStartBtn AND NOT xEStop THEN
            eState := ST_RUNNING;
        END_IF
 
    ST_RUNNING:
    yConveyorMotor := TRUE;
    yEjectorCylinder := FALSE;

    IF rtrigPart.Q THEN
        iTotalParts := iTotalParts + 1;
    END_IF

    IF rtrigDefect.Q THEN
        iDefectParts := iDefectParts + 1;
        eState := ST_WAIT_TO_EJECT;      
    END_IF

    IF xStopBtn THEN
        eState := ST_IDLE;
    END_IF

    ST_WAIT_TO_EJECT:
    yConveyorMotor := TRUE;
    yEjectorCylinder := FALSE;

    tonTravelDelay(IN := TRUE, PT := tTravelTime);
    IF tonTravelDelay.Q THEN
        tonTravelDelay(IN := FALSE);
        eState := ST_EJECTING;
    END_IF

    ST_EJECTING:
        yConveyorMotor := TRUE;
        yEjectorCylinder := TRUE;
 
        tonEject(IN := TRUE, PT := tEjectTime);
        IF tonEject.Q THEN
            tonEject(IN := FALSE);
            yEjectorCylinder := FALSE;
            eState := ST_RUNNING;
    END_IF
 
    ST_STOPPED:
        yConveyorMotor := FALSE;
        yEjectorCylinder := FALSE;
        IF NOT xEStop AND xStartBtn THEN
            eState := ST_IDLE;
        END_IF
 
END_CASE
 
// --- Пересчёт годных деталей ---
iGoodParts := iTotalParts - iDefectParts;

END_PROGRAM