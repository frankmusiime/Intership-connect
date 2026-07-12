String _normalizeIdPart(String value) {
  return value
      .trim()
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9._-]+'), '_')
      .replaceAll(RegExp(r'_+'), '_');
}

String createApplicationId(String studentId, String internshipId) {
  return '${_normalizeIdPart(studentId)}__${_normalizeIdPart(internshipId)}';
}

String createBookmarkId(String userId, String internshipId) {
  return '${_normalizeIdPart(userId)}__${_normalizeIdPart(internshipId)}';
}
