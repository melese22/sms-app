mixin LoadableData<T> {
  T? _data;
  bool _isLoading = false;
  String? _error;

  T? get data => _data;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void resetData() {
    _data = null;
    _isLoading = false;
    _error = null;
  }

  void setData(T data) {
    _data = data;
  }

  void setLoading(bool loading) {
    _isLoading = loading;
  }

  void setError(String error) {
    _error = error;
  }

  void clearError() {
    _error = null;
  }

  void reset() {
    resetData();
  }
}
