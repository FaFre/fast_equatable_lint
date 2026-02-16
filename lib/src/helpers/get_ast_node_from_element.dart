import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';

/// Helper function to get AstNode from Element
AstNode? getAstNodeFromElement(Element element) {
  final fragment = element.firstFragment;
  final library = element.library;
  if (library == null) {
    return null;
  }
  final parsedLibResult =
      element.session?.getParsedLibraryByElement(library)
          as ParsedLibraryResult?;
  final fragmentDeclarationResult = parsedLibResult?.getFragmentDeclaration(
    fragment,
  );
  return fragmentDeclarationResult?.node;
}
