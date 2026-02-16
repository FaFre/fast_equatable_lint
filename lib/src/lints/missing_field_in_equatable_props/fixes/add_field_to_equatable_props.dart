import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/source/source_range.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:collection/collection.dart';

import '../../../constants/equatable_props_field_name.dart';
import '../../../helpers/get_equatable_props_expression_infos.dart';
import '../helpers/convert_fields_names_to_single_string.dart';

/// Fix to add a missing field in equatable props
class AddFieldToEquatableProps extends ResolvedCorrectionProducer {
  /// [AddFieldToEquatableProps] constructor
  AddFieldToEquatableProps({required super.context});

  static const _fixKind = FixKind(
    'fast_equatable_lint.fix.addFieldToEquatableProps',
    80,
    'Add {0} to FastEquatable hashParameters',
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
            convertFieldsNamesToSingleString([
              ...equatablePropsExpressionDetails.fieldsNames,
              fieldElement.name!,
            ]) +
            equatablePropsExpressionDetails.lastPart,
      );
    });
  }

  @override
  List<String>? get fixArguments {
    final fieldNode = coveringNode?.thisOrAncestorOfType<FieldDeclaration>();
    if (fieldNode == null) {
      return null;
    }
    final classNode = fieldNode.thisOrAncestorOfType<ClassDeclaration>();
    if (classNode == null) {
      return null;
    }
    final classElement = classNode.declaredFragment?.element;
    if (classElement == null) {
      return null;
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
      return null;
    }
    return [fieldElement.displayName];
  }
}
