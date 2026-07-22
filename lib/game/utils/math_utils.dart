import 'dart:math';

class Vec3 {
  final double x;
  final double y;
  final double z;

  const Vec3(this.x, this.y, this.z);

  Vec3 operator +(Vec3 other) =>
      Vec3(x + other.x, y + other.y, z + other.z);

  Vec3 operator -(Vec3 other) =>
      Vec3(x - other.x, y - other.y, z - other.z);

  Vec3 operator *(double scalar) => Vec3(x * scalar, y * scalar, z * scalar);

  Vec3 operator /(double scalar) => Vec3(x / scalar, y / scalar, z / scalar);

  double get magnitude => sqrt(x * x + y * y + z * z);

  Vec3 normalize() {
    final mag = magnitude;
    if (mag == 0) return this;
    return this / mag;
  }

  double dot(Vec3 other) => x * other.x + y * other.y + z * other.z;
}

double randomBetween(double min, double max, [Random? rng]) {
  final r = rng ?? Random();
  return min + r.nextDouble() * (max - min);
}

int randomIntBetween(int min, int max, [Random? rng]) {
  final r = rng ?? Random();
  return min + r.nextInt(max - min + 1);
}
