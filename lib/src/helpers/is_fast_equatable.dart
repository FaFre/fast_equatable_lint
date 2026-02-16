import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';

/// Checks if the given [classElement] is or extends/mixes in FastEquatable
/// from the fast_equatable package.
bool isFastEquatableType(InterfaceElement classElement) {
  var visited = <InterfaceElement>{};
  var queue = <InterfaceElement>[classElement];
  while (queue.isNotEmpty) {
    var element = queue.removeLast();
    if (!visited.add(element)) continue;
    if (element.name == 'FastEquatable') {
      final source = element.firstFragment.libraryFragment.source;
      if (source.uri.toString().contains('package:fast_equatable/')) {
        return true;
      }
    }
    if (element.supertype case InterfaceType supertype) {
      queue.add(supertype.element);
    }
    for (var iface in element.interfaces) {
      queue.add(iface.element);
    }
    for (var mixin in element.mixins) {
      queue.add(mixin.element);
    }
  }
  return false;
}
