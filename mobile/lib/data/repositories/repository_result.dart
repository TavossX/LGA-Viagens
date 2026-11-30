class RepositoryResult<T> {
  const RepositoryResult({required this.data, this.fromCache = false});

  final T data;
  final bool fromCache;
}
