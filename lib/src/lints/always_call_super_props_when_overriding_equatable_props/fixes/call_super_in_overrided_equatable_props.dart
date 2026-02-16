import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/source/source_range.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';

import '../../../helpers/get_equatable_props_expression_infos.dart';
import '../../missing_field_in_equatable_props/helpers/convert_fields_names_to_single_string.dart';

/// Fix to always call super props when overriding equatable props
class CallSuperInOverridedEquatableProps extends ResolvedCorrectionProducer {
  /// [CallSuperInOverridedEquatableProps] constructor
  CallSuperInOverridedEquatableProps({required super.context});

  static const _fixKind = FixKind(
    'fast_equatable_lint.fix.callSuperInOverridedEquatableProps',
    90,
    'Call super in overrided FastEquatable hashParameters',
  );

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  FixKind get fixKind => _fixKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    // The diagnostic is reported at equatablePropsClassMember, which is a
    // ClassMember (MethodDeclaration or FieldDeclaration). The coveringNode
    // should be at or within this member. Navigate to the ClassDeclaration.
    final classNode = coveringNode?.thisOrAncestorOfType<ClassDeclaration>();
    if (classNode == null) {
      return;
    }

    final equatablePropsExpressionDetails =
        classNode.equatablePropsExpressionDetails;
    if (equatablePropsExpressionDetails == null) {
      return;
    }

    await builder.addDartFileEdit(file, (dartFileEditBuilder) {
      dartFileEditBuilder.addSimpleReplacement(
        SourceRange(
          equatablePropsExpressionDetails.offset,
          equatablePropsExpressionDetails.length,
        ),
        '${equatablePropsExpressionDetails.initialPart}super.hashParameters..addAll(${convertFieldsNamesToSingleString(equatablePropsExpressionDetails.fieldsNames)})${equatablePropsExpressionDetails.lastPart}',
      );
    });
  }
}
