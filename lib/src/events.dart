/// {@template mescla_merge_attempt}
/// Event when two items are attempt to be merged
/// {@endtemplate}
class MesclaMergeAttempt<T> {
  /// {@macro mescla_merge_attempt}
  const MesclaMergeAttempt({
    required this.source,
    required this.target,
    required this.sourceCoordinate,
    required this.targetCoordinate,
  });

  /// The name of the item being merged
  final T source;

  /// The name of the item being merged into
  final T target;

  /// The coordinates of the source item
  final (int, int) sourceCoordinate;

  /// The coordinates of the target item
  final (int, int) targetCoordinate;
}

/// {@template mescla_merge_event_result}
/// Base class for the result of a merge event.
/// {@endtemplate}
sealed class MesclaMergeEventResult<T> {
  /// {@macro mescla_merge_event_result}
  const MesclaMergeEventResult();
}

/// {@template mescla_merge_event_success}
/// Event when a merge is successful
/// {@endtemplate}
class MesclaMergeEventSuccess<T> extends MesclaMergeEventResult<T> {
  /// {@macro mescla_merge_event_success}
  const MesclaMergeEventSuccess({
    required this.result,
  });

  /// The result of the merge
  final T result;
}

/// {@template mescla_merge_event_failure}
/// Event when a merge fails
/// {@endtemplate}
class MesclaMergeEventFailure<T> extends MesclaMergeEventResult<T> {
  /// {@macro mescla_merge_event_failure}
  const MesclaMergeEventFailure();
}

/// {@template mescla_merge_event_swap}
/// Event when two items should be swapped
/// {@endtemplate}
class MesclaMergeEventSwap<T> extends MesclaMergeEventResult<T> {
  /// {@macro mescla_merge_event_swap}
  const MesclaMergeEventSwap();
}
