import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import '../../helpers/get_equatable_props_expression_infos.dart';
import '../../helpers/get_has_override_equatable_props_in_super_class.dart';

/// Lint to make props override call super.props if needed
class AlwaysCallSuperPropsWhenOverridingEquatableProps extends AnalysisRule {
  /// [AlwaysCallSuperPropsWhenOverridingEquatableProps] constructor
  AlwaysCallSuperPropsWhenOverridingEquatableProps()
    : super(
        name: 'always_call_super_props_when_overriding_equatable_props',
        description:
            'Dont forget to call super.hashParameters when overriding FastEquatable hashParameters',
      );

  /// The diagnostic code for this rule.
  static const code = LintCode(
    'always_call_super_props_when_overriding_equatable_props',
    'Dont forget to call super.hashParameters when overriding FastEquatable hashParameters',
    uniqueName:
        'LintCode.always_call_super_props_when_overriding_equatable_props',
  );

  @override
  DiagnosticCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _SuperPropsVisitor(this);
    registry.addClassDeclaration(this, visitor);
  }
}

class _SuperPropsVisitor extends SimpleAstVisitor<void> {
  _SuperPropsVisitor(this.rule);

  final AnalysisRule rule;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    final classSuperTypeElement =
        node.declaredFragment!.element.supertype?.element;

    if (classSuperTypeElement == null) {
      return;
    }

    final hasOverrideEquatablePropsInSuperClass =
        getHasOverrideEquatablePropsInSuperClass(classSuperTypeElement);

    if (!hasOverrideEquatablePropsInSuperClass) {
      return;
    }

    final equatablePropsClassMember = node.equatablePropsClassMember;
    if (equatablePropsClassMember == null) {
      return;
    }

    final doesPropsCallSuper = equatablePropsClassMember.toString().contains(
      'super.hashParameters',
    );
    if (doesPropsCallSuper) {
      return;
    }

    final equatablePropsExpressionDetails =
        node.equatablePropsExpressionDetails;
    if (equatablePropsExpressionDetails == null) {
      return;
    }

    rule.reportAtNode(equatablePropsClassMember);
  }
}
