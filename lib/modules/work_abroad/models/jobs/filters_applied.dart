class FiltersApplied {
  final int? countryId;
  final int? categoryId;
  final int? continentId;
  final String? gender;
  final String? search;
  final bool? hasFilters;

  const FiltersApplied({
    this.countryId,
    this.categoryId,
    this.continentId,
    this.gender,
    this.search,
    this.hasFilters,
  });

  factory FiltersApplied.fromJson(Map<String, dynamic> json) {
    return FiltersApplied(
      countryId: json['country_id'],
      categoryId: json['category_id'],
      continentId: json['continent_id'],
      gender: json['gender'],
      search: json['search'],
      hasFilters: json['has_filters'] ?? false,
    );
  }

  Map<String, dynamic> toJson() => {
    'country_id': countryId,
    'category_id': categoryId,
    'continent_id': continentId,
    'gender': gender,
    'search': search,
    'has_filters': hasFilters,
  };
}
