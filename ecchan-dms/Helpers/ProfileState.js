.pragma library

// How many points each curve has
const curveSizes = {
    cpuFanCurveWmi2: 7,
    cpuTempCurveWmi2: 7,
    cpuHysteresisCurveWmi2: 6,
    gpuFanCurveWmi2: 7,
    gpuTempCurveWmi2: 7,
    gpuHysteresisCurveWmi2: 6
};

const curveKeys = Object.keys(curveSizes);

function _isZero(curve) {
    return Array.from(curve).every(n => n === 0);
}

// All zeros is what the client reports for a curve it never read, and writing it would stop the fans.
// Zero hysteresis is a legitimate setting, so it only counts as unread if its temp curve does too.
function _isValid(state, key) {
    const curve = state[key];
    if (curve == null || curve.length !== curveSizes[key]) {
        return false;
    }

    if (!key.includes("Hysteresis")) {
        return !_isZero(curve);
    }

    const temp = state[key.replace("Hysteresis", "Temp")];
    return !_isZero(curve) || (temp != null && !_isZero(temp));
}

/**
 * Copy state without the values that were never read from the EC.
 */
function clean(state) {
    const out = Object.assign({}, state);

    for (const key of curveKeys) {
        if (!_isValid(state ?? {}, key)) {
            delete out[key];
        }
    }

    for (const key of ["shiftMode", "fanMode"]) {
        if (out[key] === "Null") {
            delete out[key];
        }
    }

    return out;
}

/**
 * Clean state, then fill in the missing curves from fallback.
 */
function withCurves(state, fallback) {
    const out = clean(state);
    const from = clean(fallback);

    for (const key of curveKeys) {
        if (out[key] == null && from[key] != null) {
            out[key] = Array.from(from[key]);
        }
    }

    return out;
}
