import 'package:analysis_server_plugin/edit/dart/correction_producer.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/source/source_range.dart';
import 'package:analyzer_plugin/utilities/change_builder/change_builder_core.dart';
import 'package:analyzer_plugin/utilities/fixes/fixes.dart';
import 'package:collection/collection.dart';

import '../../../constants/equatable_props_field_name.dart';
import '../../../helpers/get_equatable_props_expression_infos.dart';
import '../../../helpers/get_has_override_equatable_props_in_super_class.dart';
import '../helpers/get_equatable_props_override_with_fields.dart';

/// Fix to create missing equatable props with a missing field in it
class CreateEquatablePropsWithFieldInIt extends ResolvedCorrectionProducer {
  /// [CreateEquatablePropsWithFieldInIt] constructor
  CreateEquatablePropsWithFieldInIt({required super.context});

  static const _fixKind = FixKind(
    'fast_equatable_lint.fix.createEquatablePropsWithFieldInIt',
    80,
    'Create FastEquatable hashParameters override with {0} in it',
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

    // Only applicable when hashParameters doesn't exist yet
    final equatablePropsExpressionDetails =
        classNode.equatablePropsExpressionDetails;
    if (equatablePropsExpressionDetails != null) {
      return;
    }

    final classSuperTypeElement = classElement.supertype?.element;
    if (classSuperTypeElement == null) {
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

    await builder.addDartFileEdit(file, (dartFileEditBuilder) {
      dartFileEditBuilder.addSimpleReplacement(
        SourceRange(classNode.offset + classNode.length - 2, 1),
        getEquatablePropsOverrideWithFields(
          fieldsNames: [fieldElement.displayName],
          hasOverrideEquatablePropsInSuperClass:
              getHasOverrideEquatablePropsInSuperClass(classSuperTypeElement),
        ),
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
