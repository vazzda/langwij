/// Which segment the main vocabulary screen shows unfolded. At most one is
/// unfolded.
class VocabFoldState {
  const VocabFoldState({required this.unfoldedSegmentId});

  /// Null when every segment is folded.
  final String? unfoldedSegmentId;
}
