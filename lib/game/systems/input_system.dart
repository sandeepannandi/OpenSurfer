import 'dart:ui' show Offset;

import 'package:flutter/services.dart';

import '../components/player/player_component.dart';

enum SwipeDirection { left, right, up, down }

class InputSystem {
  LogicalKeyboardKey? _pendingKey;
  SwipeDirection? _pendingSwipe;
  bool _tapped = false;
  Offset? _touchStart;
  Offset? _touchEnd;

  static const double swipeThreshold = 30.0;

  void onKeyDown(LogicalKeyboardKey key) {
    _pendingKey = key;
  }

  void onKeyUp(LogicalKeyboardKey key) {
    if (_pendingKey == key) {
      _pendingKey = null;
    }
  }

  PlayerAction? getAction(double dt) {
    if (_pendingKey != null) {
      final key = _pendingKey!;
      _pendingKey = null;

      if (key == LogicalKeyboardKey.arrowLeft ||
          key == LogicalKeyboardKey.keyA) {
        return PlayerAction.moveLeft;
      }
      if (key == LogicalKeyboardKey.arrowRight ||
          key == LogicalKeyboardKey.keyD) {
        return PlayerAction.moveRight;
      }
      if (key == LogicalKeyboardKey.arrowUp ||
          key == LogicalKeyboardKey.keyW ||
          key == LogicalKeyboardKey.space) {
        return PlayerAction.jump;
      }
      if (key == LogicalKeyboardKey.arrowDown ||
          key == LogicalKeyboardKey.keyS) {
        return PlayerAction.slide;
      }
    }

    if (_pendingSwipe != null) {
      final swipe = _pendingSwipe!;
      _pendingSwipe = null;
      if (swipe == SwipeDirection.left) return PlayerAction.moveLeft;
      if (swipe == SwipeDirection.right) return PlayerAction.moveRight;
      if (swipe == SwipeDirection.up) return PlayerAction.jump;
      if (swipe == SwipeDirection.down) return PlayerAction.slide;
    }

    if (_tapped) {
      _tapped = false;
      return PlayerAction.jump;
    }

    return null;
  }

  void onPointerDown(Offset position) {
    _touchStart = position;
  }

  void onPointerUp(Offset position) {
    _touchEnd = position;

    if (_touchStart != null && _touchEnd != null) {
      final dx = _touchEnd!.dx - _touchStart!.dx;
      final dy = _touchEnd!.dy - _touchStart!.dy;
      final absDx = dx.abs();
      final absDy = dy.abs();

      if (absDx < swipeThreshold && absDy < swipeThreshold) {
        return;
      }

      if (absDx > absDy) {
        _pendingSwipe = dx > 0 ? SwipeDirection.right : SwipeDirection.left;
      } else {
        _pendingSwipe = dy > 0 ? SwipeDirection.down : SwipeDirection.up;
      }
    }

    _touchStart = null;
    _touchEnd = null;
  }

  void onTap() {
    _tapped = true;
  }

  void clear() {
    _pendingKey = null;
    _pendingSwipe = null;
    _tapped = false;
    _touchStart = null;
    _touchEnd = null;
  }
}
