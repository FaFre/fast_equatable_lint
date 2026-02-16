import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:collection/collection.dart';

import '../../constants/equatable_props_field_name.dart';
import '../../helpers/get_equatable_props_expression_infos.dart';
import '../../helpers/is_fast_equatable.dart';

/// Lint to add missing fields to equatable props
class MissingFieldInEquatableProps extends AnalysisRule {
  /// The diagnostic code for this rule.
  static const code = LintCode(
    'missing_field_in_equatable_props',
    'Every field of your class should be in FastEquatable hashParameters',
    uniqueName: 'LintCode.missing_field_in_equatable_props',
  );

  /// [MissingFieldInEquatableProps] constructor
  MissingFieldInEquatableProps()
    : super(
        name: 'missing_field_in_equatable_props',
        description:
            'Every field of your class should be in FastEquatable hashParameters',
      );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _MissingFieldVisitor(this);
    registry.addFieldDeclaration(this, visitor);
  }
}

class _MissingFieldVisitor extends SimpleAstVisitor<void> {
  final AnalysisRule rule;

  _MissingFieldVisitor(this.rule);

  @override
  void visitFieldDeclaration(FieldDeclaration node) {
    final classNode = node.thisOrAncestorOfType<ClassDeclaration>();
    if (classNode == null) {
      return;
    }

    final classElement = classNode.declaredFragment?.element;
    if (classElement == null) {
      return;
    }

    if (!isFastEquatableType(classElement)) {
      return;
    }

    // ignore: deprecated_member_use
    final watchableFields = classElement.fields
        .where((field) => field.isOriginDeclaration)
        .where((field) => !field.isStatic)
        .where((field) => field.displayName != equatablePropsFieldName)
        .toList();

    final fieldElement = watchableFields.firstWhereOrNull(
      (field) =>
          node.toString().contains('$field ') ||
          node.toString().contains('$field;'),
    );

    if (fieldElement == null) {
      return;
    }

    final equatablePropsExpressionDetails =
        classNode.equatablePropsExpressionDetails;

    final equatablePropsFieldsNames =
        equatablePropsExpressionDetails?.fieldsNames;

    final isFieldInEquatableProps =
        equatablePropsFieldsNames?.contains(fieldElement.displayName) ?? false;

    if (!isFieldInEquatableProps) {
      rule.reportAtNode(node);
    }
  }
}
