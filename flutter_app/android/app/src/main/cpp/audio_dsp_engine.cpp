// ============================================================================
// Ecosistema Exponencial de Teoría Musical — Módulo C++ DSP de Baja Latencia
// Motor de síntesis 12-TET / 5-Limit JI / 7-Limit JI + Pipeline Pitch YIN (7 pasos)
// Diseñado para integración JNI/Oboe en Android Tablet y WASAPI/ASIO en Windows
// ============================================================================

#include <cmath>
#include <cstdint>
#include <vector>
#include <algorithm>

namespace ecosistema_dsp {

constexpr double kPi = 3.14159265358979323846;

enum class TuningSystem : int {
  k12Tet = 0,
  k5LimitJi = 1,
  k7LimitJi = 2,
};

// Proporciones exactas respecto a la tónica del tono activo
static const double kRatios5Limit[12] = {
  1.0, 16.0/15.0, 9.0/8.0, 6.0/5.0, 5.0/4.0, 4.0/3.0,
  45.0/32.0, 3.0/2.0, 8.0/5.0, 5.0/3.0, 9.0/5.0, 15.0/8.0
};

static const double kRatios7Limit[12] = {
  1.0, 15.0/14.0, 8.0/7.0, 7.0/6.0, 5.0/4.0, 4.0/3.0,
  7.0/5.0, 3.0/2.0, 8.0/5.0, 5.0/3.0, 7.0/4.0, 15.0/8.0
};

double midiToFrequencyHz(int midiNote, int tonicPitchClass, TuningSystem system, double a4Hz = 440.0) {
  if (system == TuningSystem::k12Tet) {
    return a4Hz * std::pow(2.0, (midiNote - 69) / 12.0);
  }
  const int tonicMidiBase = 60 + ((tonicPitchClass % 12) + 12) % 12;
  const double tonicHz = a4Hz * std::pow(2.0, (tonicMidiBase - 69) / 12.0);
  const int semitoneDelta = midiNote - tonicMidiBase;
  const int degree = ((semitoneDelta % 12) + 12) % 12;
  const int octaveShift = static_cast<int>(std::floor(static_cast<double>(semitoneDelta) / 12.0));
  const double ratio = (system == TuningSystem::k5LimitJi)
      ? kRatios5Limit[degree]
      : kRatios7Limit[degree];
  return tonicHz * ratio * std::pow(2.0, octaveShift);
}

struct PitchFrameResult {
  double frequencyHz;
  int nearestMidi;
  double centsDeviation;
  bool voiced;
};

// Pipeline de 7 pasos YIN para detección vocal/instrumental en tiempo real
PitchFrameResult analyzePitchYin7Step(const float* samples, int length, int sampleRate) {
  PitchFrameResult out{0.0, 0, 0.0, false};
  if (!samples || length < 512) return out;

  // Paso 1 & 2: Remoción de offset DC y cálculo de RMS (Noise Gate)
  double mean = 0.0;
  for (int i = 0; i < length; ++i) mean += samples[i];
  mean /= length;

  std::vector<double> buf(length);
  double energy = 0.0;
  for (int i = 0; i < length; ++i) {
    const double centered = samples[i] - mean;
    // Paso 3 & 4: Ventana de Hann suave
    const double w = 0.5 * (1.0 - std::cos((2.0 * kPi * i) / (length - 1)));
    buf[i] = centered * w;
    energy += centered * centered;
  }
  const double rms = std::sqrt(energy / length);
  if (rms < 0.012) return out;

  // Paso 5: Función de diferencia cuadrática
  const int half = length / 2;
  std::vector<double> diff(half, 0.0);
  for (int tau = 1; tau < half; ++tau) {
    double sum = 0.0;
    for (int i = 0; i < half; ++i) {
      const double d = buf[i] - buf[i + tau];
      sum += d * d;
    }
    diff[tau] = sum;
  }

  // Paso 6: Diferencia media normalizada acumulada (CMNDF)
  std::vector<double> cmndf(half, 1.0);
  double running = 0.0;
  for (int tau = 1; tau < half; ++tau) {
    running += diff[tau];
    cmndf[tau] = (running > 1e-9) ? (diff[tau] * tau / running) : 1.0;
  }

  int bestTau = -1;
  for (int tau = 2; tau < half - 1; ++tau) {
    if (cmndf[tau] < 0.15) {
      while (tau + 1 < half && cmndf[tau + 1] < cmndf[tau]) ++tau;
      bestTau = tau;
      break;
    }
  }
  if (bestTau <= 0) return out;

  // Paso 7: Interpolación parabólica para resolución sub-muestra (< 1 cent)
  double betterTau = static_cast<double>(bestTau);
  if (bestTau > 0 && bestTau < half - 1) {
    const double s0 = cmndf[bestTau - 1];
    const double s1 = cmndf[bestTau];
    const double s2 = cmndf[bestTau + 1];
    const double denom = (2.0 * s1 - s2 - s0);
    if (std::abs(denom) > 1e-9) {
      betterTau += 0.5 * (s2 - s0) / denom;
    }
  }

  const double hz = static_cast<double>(sampleRate) / betterTau;
  if (hz < 70.0 || hz > 1200.0) return out;

  const double midiExact = 69.0 + 12.0 * std::log2(hz / 440.0);
  const int nearestMidi = static_cast<int>(std::llround(midiExact));
  out.frequencyHz = hz;
  out.nearestMidi = nearestMidi;
  out.centsDeviation = (midiExact - nearestMidi) * 100.0;
  out.voiced = true;
  return out;
}

} // namespace ecosistema_dsp
