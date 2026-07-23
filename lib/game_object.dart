enum ObjectType { obstacle, tree, coin, bush }

class GameObject {
  double worldX;
  double worldY;
  double absoluteZ;
  ObjectType type;

  GameObject({
    required this.worldX,
    required this.worldY,
    required this.absoluteZ,
    required this.type,
  });
}
