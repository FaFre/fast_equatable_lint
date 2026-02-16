import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';

import 'src/lints/always_call_super_props_when_overriding_equatable_props/always_call_super_props_when_overriding_equatable_props.dart';
import 'src/lints/always_call_super_props_when_overriding_equatable_props/fixes/call_super_in_overrided_equatable_props.dart';
import 'src/lints/missing_field_in_equatable_props/fixes/add_every_fields_to_equatable_props.dart';
import 'src/lints/missing_field_in_equatable_props/fixes/add_field_to_equatable_props.dart';
import 'src/lints/missing_field_in_equatable_props/fixes/create_equatable_props_every_fields_in_it.dart';
import 'src/lints/missing_field_in_equatable_props/fixes/create_equatable_props_with_field_in_it.dart';
import 'src/lints/missing_field_in_equatable_props/missing_field_in_equatable_props.dart';

/// Entry point for the fast_equatable_lint plugin
final plugin = FastEquatableLintPlugin();

/// Fast Equatable lint plugin
class FastEquatableLintPlugin extends Plugin {
  @override
  String get name => 'fast_equatable_lint';

  @override
  void register(PluginRegistry registry) {
    // Register rules
    registry.registerWarningRule(MissingFieldInEquatableProps());
    registry.registerWarningRule(
      AlwaysCallSuperPropsWhenOverridingEquatableProps(),
    );

    // Register fixes for missing_field_in_equatable_props
    registry.registerFixForRule(
      MissingFieldInEquatableProps.code,
      AddFieldToEquatableProps.new,
    );
    registry.registerFixForRule(
      MissingFieldInEquatableProps.code,
      AddEveryFieldsToEquatableProps.new,
    );
    registry.registerFixForRule(
      MissingFieldInEquatableProps.code,
      CreateEquatablePropsWithFieldInIt.new,
    );
    registry.registerFixForRule(
      MissingFieldInEquatableProps.code,
      CreateEquatablePropsWithEveryFieldsInIt.new,
    );

    // Register fix for always_call_super_props_when_overriding_equatable_props
    registry.registerFixForRule(
      AlwaysCallSuperPropsWhenOverridingEquatableProps.code,
      CallSuperInOverridedEquatableProps.new,
    );
  }
}
