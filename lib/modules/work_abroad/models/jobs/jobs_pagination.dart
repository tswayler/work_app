class JobsPagination {
  final int? currentPage;
  final int? perPage;
  final int? total;
  final int? lastPage;
  final bool? hasMore;
  final int? from;
  final int? to;

  const JobsPagination({
    this.currentPage,
    this.perPage,
    this.total,
    this.lastPage,
    this.hasMore,
    this.from,
    this.to,
  });

  factory JobsPagination.fromJson(Map<String, dynamic> json) {
    return JobsPagination(
      currentPage: json['current_page'],
      perPage: json['per_page'],
      total: json['total'],
      lastPage: json['last_page'],
      hasMore: json['has_more'],
      from: json['from'],
      to: json['to'],
    );
  }

  Map<String, dynamic> toJson() => {
    'current_page': currentPage,
    'per_page': perPage,
    'total': total,
    'last_page': lastPage,
    'has_more': hasMore,
    'from': from,
    'to': to,
  };
}
