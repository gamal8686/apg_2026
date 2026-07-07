class ModelCompany {
  final int id;
  final String companyName;

  ModelCompany(this.id, this.companyName);

  ModelCompany.fromJson(Map<String, dynamic> json)
    : id = json['id']??0,
      companyName = json['company_name'] ?? '';
}
