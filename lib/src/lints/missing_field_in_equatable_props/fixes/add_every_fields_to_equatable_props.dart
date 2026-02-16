import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/source/source_range.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:collection/collection.dart';

import '../../../constants/equatable_props_field_name.dart';
import '../../../helpers/get_equatable_props_expression_infos.dart';
import '../helpers/convert_fields_names_to_single_string.dart';

/// Fix to add every missing fields in equatable props
class AddEveryFieldsToEquatableProps extends ResolvedCorrectionProducer {
  /// [AddEveryFieldsToEquatableProps] constructor
  AddEveryFieldsToEquatableProps({required super.context});

  static const _fixKind = FixKind(
    'fast_equatable_lint.fix.addEveryFieldsToEquatableProps',
    90,
    'Add every missing fields to FastEquatable hashParameters',
  );

  @override
  CorrectionApplicability get applicability =>
      CorrectionApplicability.singleLocation;

  @override
  FixKind get fixKind => _fixKind;

  @override
  Future<void> compute(ChangeBuilder builder) async {
    final fieldNode = coveringNode?.thisOrAncestorOfType<FieldDeclaration>();
    if (fieldNode == null) {
      return;
    }

    final classNode = fieldNode.thisOrAncestorOfType<ClassDeclaration>();
    if (classNode == null) {
      return;
    }

    final classElement = classNode.declaredFragment?.element;
    if (classElement == null) {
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
          fieldNode.toString().contains('$field ') ||
          fieldNode.toString().contains('$field;'),
    );

    if (fieldElement == null) {
      return;
    }

    // Skip if there's only one field (same as AddFieldToEquatableProps)
    final fieldsToAdd = watchableFields
        .map((field) => field.displayName)
        .toList();
    if (fieldsToAdd.equals([fieldElement.displayName])) {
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
        equatablePropsExpressionDetails.initialPart +
            convertFieldsNamesToSingleString(
              watchableFields.map((field) => field.displayName).toList(),
            ) +
            equatablePropsExpressionDetails.lastPart,
      );
    });
  }
}
