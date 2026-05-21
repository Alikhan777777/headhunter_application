// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'headhunter_db.dart';

// ignore_for_file: type=lint
class $DbJobTable extends DbJob with TableInfo<$DbJobTable, DbJobData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DbJobTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _companyMeta =
      const VerificationMeta('company');
  @override
  late final GeneratedColumn<String> company = GeneratedColumn<String>(
      'company', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _locationMeta =
      const VerificationMeta('location');
  @override
  late final GeneratedColumn<String> location = GeneratedColumn<String>(
      'location', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _salaryMeta = const VerificationMeta('salary');
  @override
  late final GeneratedColumn<String> salary = GeneratedColumn<String>(
      'salary', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isBookmarkedMeta =
      const VerificationMeta('isBookmarked');
  @override
  late final GeneratedColumn<bool> isBookmarked = GeneratedColumn<bool>(
      'is_bookmarked', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("is_bookmarked" IN (0, 1))'));
  static const VerificationMeta _appliedAtMeta =
      const VerificationMeta('appliedAt');
  @override
  late final GeneratedColumn<String> appliedAt = GeneratedColumn<String>(
      'applied_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        title,
        company,
        location,
        description,
        salary,
        isBookmarked,
        appliedAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'db_job';
  @override
  VerificationContext validateIntegrity(Insertable<DbJobData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('company')) {
      context.handle(_companyMeta,
          company.isAcceptableOrUnknown(data['company']!, _companyMeta));
    } else if (isInserting) {
      context.missing(_companyMeta);
    }
    if (data.containsKey('location')) {
      context.handle(_locationMeta,
          location.isAcceptableOrUnknown(data['location']!, _locationMeta));
    } else if (isInserting) {
      context.missing(_locationMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('salary')) {
      context.handle(_salaryMeta,
          salary.isAcceptableOrUnknown(data['salary']!, _salaryMeta));
    } else if (isInserting) {
      context.missing(_salaryMeta);
    }
    if (data.containsKey('is_bookmarked')) {
      context.handle(
          _isBookmarkedMeta,
          isBookmarked.isAcceptableOrUnknown(
              data['is_bookmarked']!, _isBookmarkedMeta));
    } else if (isInserting) {
      context.missing(_isBookmarkedMeta);
    }
    if (data.containsKey('applied_at')) {
      context.handle(_appliedAtMeta,
          appliedAt.isAcceptableOrUnknown(data['applied_at']!, _appliedAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbJobData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbJobData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      company: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}company'])!,
      location: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}location'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description'])!,
      salary: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}salary'])!,
      isBookmarked: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_bookmarked'])!,
      appliedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}applied_at']),
    );
  }

  @override
  $DbJobTable createAlias(String alias) {
    return $DbJobTable(attachedDatabase, alias);
  }
}

class DbJobData extends DataClass implements Insertable<DbJobData> {
  final int id;
  final String title;
  final String company;
  final String location;
  final String description;
  final String salary;
  final bool isBookmarked;
  final String? appliedAt;
  const DbJobData(
      {required this.id,
      required this.title,
      required this.company,
      required this.location,
      required this.description,
      required this.salary,
      required this.isBookmarked,
      this.appliedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['company'] = Variable<String>(company);
    map['location'] = Variable<String>(location);
    map['description'] = Variable<String>(description);
    map['salary'] = Variable<String>(salary);
    map['is_bookmarked'] = Variable<bool>(isBookmarked);
    if (!nullToAbsent || appliedAt != null) {
      map['applied_at'] = Variable<String>(appliedAt);
    }
    return map;
  }

  DbJobCompanion toCompanion(bool nullToAbsent) {
    return DbJobCompanion(
      id: Value(id),
      title: Value(title),
      company: Value(company),
      location: Value(location),
      description: Value(description),
      salary: Value(salary),
      isBookmarked: Value(isBookmarked),
      appliedAt: appliedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(appliedAt),
    );
  }

  factory DbJobData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbJobData(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      company: serializer.fromJson<String>(json['company']),
      location: serializer.fromJson<String>(json['location']),
      description: serializer.fromJson<String>(json['description']),
      salary: serializer.fromJson<String>(json['salary']),
      isBookmarked: serializer.fromJson<bool>(json['isBookmarked']),
      appliedAt: serializer.fromJson<String?>(json['appliedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'company': serializer.toJson<String>(company),
      'location': serializer.toJson<String>(location),
      'description': serializer.toJson<String>(description),
      'salary': serializer.toJson<String>(salary),
      'isBookmarked': serializer.toJson<bool>(isBookmarked),
      'appliedAt': serializer.toJson<String?>(appliedAt),
    };
  }

  DbJobData copyWith(
          {int? id,
          String? title,
          String? company,
          String? location,
          String? description,
          String? salary,
          bool? isBookmarked,
          Value<String?> appliedAt = const Value.absent()}) =>
      DbJobData(
        id: id ?? this.id,
        title: title ?? this.title,
        company: company ?? this.company,
        location: location ?? this.location,
        description: description ?? this.description,
        salary: salary ?? this.salary,
        isBookmarked: isBookmarked ?? this.isBookmarked,
        appliedAt: appliedAt.present ? appliedAt.value : this.appliedAt,
      );
  DbJobData copyWithCompanion(DbJobCompanion data) {
    return DbJobData(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      company: data.company.present ? data.company.value : this.company,
      location: data.location.present ? data.location.value : this.location,
      description:
          data.description.present ? data.description.value : this.description,
      salary: data.salary.present ? data.salary.value : this.salary,
      isBookmarked: data.isBookmarked.present
          ? data.isBookmarked.value
          : this.isBookmarked,
      appliedAt: data.appliedAt.present ? data.appliedAt.value : this.appliedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbJobData(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('company: $company, ')
          ..write('location: $location, ')
          ..write('description: $description, ')
          ..write('salary: $salary, ')
          ..write('isBookmarked: $isBookmarked, ')
          ..write('appliedAt: $appliedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, company, location, description,
      salary, isBookmarked, appliedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbJobData &&
          other.id == this.id &&
          other.title == this.title &&
          other.company == this.company &&
          other.location == this.location &&
          other.description == this.description &&
          other.salary == this.salary &&
          other.isBookmarked == this.isBookmarked &&
          other.appliedAt == this.appliedAt);
}

class DbJobCompanion extends UpdateCompanion<DbJobData> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> company;
  final Value<String> location;
  final Value<String> description;
  final Value<String> salary;
  final Value<bool> isBookmarked;
  final Value<String?> appliedAt;
  const DbJobCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.company = const Value.absent(),
    this.location = const Value.absent(),
    this.description = const Value.absent(),
    this.salary = const Value.absent(),
    this.isBookmarked = const Value.absent(),
    this.appliedAt = const Value.absent(),
  });
  DbJobCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required String company,
    required String location,
    required String description,
    required String salary,
    required bool isBookmarked,
    this.appliedAt = const Value.absent(),
  })  : title = Value(title),
        company = Value(company),
        location = Value(location),
        description = Value(description),
        salary = Value(salary),
        isBookmarked = Value(isBookmarked);
  static Insertable<DbJobData> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? company,
    Expression<String>? location,
    Expression<String>? description,
    Expression<String>? salary,
    Expression<bool>? isBookmarked,
    Expression<String>? appliedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (company != null) 'company': company,
      if (location != null) 'location': location,
      if (description != null) 'description': description,
      if (salary != null) 'salary': salary,
      if (isBookmarked != null) 'is_bookmarked': isBookmarked,
      if (appliedAt != null) 'applied_at': appliedAt,
    });
  }

  DbJobCompanion copyWith(
      {Value<int>? id,
      Value<String>? title,
      Value<String>? company,
      Value<String>? location,
      Value<String>? description,
      Value<String>? salary,
      Value<bool>? isBookmarked,
      Value<String?>? appliedAt}) {
    return DbJobCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      company: company ?? this.company,
      location: location ?? this.location,
      description: description ?? this.description,
      salary: salary ?? this.salary,
      isBookmarked: isBookmarked ?? this.isBookmarked,
      appliedAt: appliedAt ?? this.appliedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (company.present) {
      map['company'] = Variable<String>(company.value);
    }
    if (location.present) {
      map['location'] = Variable<String>(location.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (salary.present) {
      map['salary'] = Variable<String>(salary.value);
    }
    if (isBookmarked.present) {
      map['is_bookmarked'] = Variable<bool>(isBookmarked.value);
    }
    if (appliedAt.present) {
      map['applied_at'] = Variable<String>(appliedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DbJobCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('company: $company, ')
          ..write('location: $location, ')
          ..write('description: $description, ')
          ..write('salary: $salary, ')
          ..write('isBookmarked: $isBookmarked, ')
          ..write('appliedAt: $appliedAt')
          ..write(')'))
        .toString();
  }
}

class $DbCandidateTable extends DbCandidate
    with TableInfo<$DbCandidateTable, DbCandidateData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DbCandidateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _emailMeta = const VerificationMeta('email');
  @override
  late final GeneratedColumn<String> email = GeneratedColumn<String>(
      'email', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _positionMeta =
      const VerificationMeta('position');
  @override
  late final GeneratedColumn<String> position = GeneratedColumn<String>(
      'position', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _skillsMeta = const VerificationMeta('skills');
  @override
  late final GeneratedColumn<String> skills = GeneratedColumn<String>(
      'skills', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isSavedMeta =
      const VerificationMeta('isSaved');
  @override
  late final GeneratedColumn<bool> isSaved = GeneratedColumn<bool>(
      'is_saved', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_saved" IN (0, 1))'));
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, email, position, skills, isSaved];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'db_candidate';
  @override
  VerificationContext validateIntegrity(Insertable<DbCandidateData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('email')) {
      context.handle(
          _emailMeta, email.isAcceptableOrUnknown(data['email']!, _emailMeta));
    } else if (isInserting) {
      context.missing(_emailMeta);
    }
    if (data.containsKey('position')) {
      context.handle(_positionMeta,
          position.isAcceptableOrUnknown(data['position']!, _positionMeta));
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('skills')) {
      context.handle(_skillsMeta,
          skills.isAcceptableOrUnknown(data['skills']!, _skillsMeta));
    } else if (isInserting) {
      context.missing(_skillsMeta);
    }
    if (data.containsKey('is_saved')) {
      context.handle(_isSavedMeta,
          isSaved.isAcceptableOrUnknown(data['is_saved']!, _isSavedMeta));
    } else if (isInserting) {
      context.missing(_isSavedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbCandidateData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbCandidateData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      email: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}email'])!,
      position: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}position'])!,
      skills: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}skills'])!,
      isSaved: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_saved'])!,
    );
  }

  @override
  $DbCandidateTable createAlias(String alias) {
    return $DbCandidateTable(attachedDatabase, alias);
  }
}

class DbCandidateData extends DataClass implements Insertable<DbCandidateData> {
  final int id;
  final String name;
  final String email;
  final String position;
  final String skills;
  final bool isSaved;
  const DbCandidateData(
      {required this.id,
      required this.name,
      required this.email,
      required this.position,
      required this.skills,
      required this.isSaved});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['email'] = Variable<String>(email);
    map['position'] = Variable<String>(position);
    map['skills'] = Variable<String>(skills);
    map['is_saved'] = Variable<bool>(isSaved);
    return map;
  }

  DbCandidateCompanion toCompanion(bool nullToAbsent) {
    return DbCandidateCompanion(
      id: Value(id),
      name: Value(name),
      email: Value(email),
      position: Value(position),
      skills: Value(skills),
      isSaved: Value(isSaved),
    );
  }

  factory DbCandidateData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbCandidateData(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      email: serializer.fromJson<String>(json['email']),
      position: serializer.fromJson<String>(json['position']),
      skills: serializer.fromJson<String>(json['skills']),
      isSaved: serializer.fromJson<bool>(json['isSaved']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'email': serializer.toJson<String>(email),
      'position': serializer.toJson<String>(position),
      'skills': serializer.toJson<String>(skills),
      'isSaved': serializer.toJson<bool>(isSaved),
    };
  }

  DbCandidateData copyWith(
          {int? id,
          String? name,
          String? email,
          String? position,
          String? skills,
          bool? isSaved}) =>
      DbCandidateData(
        id: id ?? this.id,
        name: name ?? this.name,
        email: email ?? this.email,
        position: position ?? this.position,
        skills: skills ?? this.skills,
        isSaved: isSaved ?? this.isSaved,
      );
  DbCandidateData copyWithCompanion(DbCandidateCompanion data) {
    return DbCandidateData(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      email: data.email.present ? data.email.value : this.email,
      position: data.position.present ? data.position.value : this.position,
      skills: data.skills.present ? data.skills.value : this.skills,
      isSaved: data.isSaved.present ? data.isSaved.value : this.isSaved,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbCandidateData(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('email: $email, ')
          ..write('position: $position, ')
          ..write('skills: $skills, ')
          ..write('isSaved: $isSaved')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, email, position, skills, isSaved);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbCandidateData &&
          other.id == this.id &&
          other.name == this.name &&
          other.email == this.email &&
          other.position == this.position &&
          other.skills == this.skills &&
          other.isSaved == this.isSaved);
}

class DbCandidateCompanion extends UpdateCompanion<DbCandidateData> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> email;
  final Value<String> position;
  final Value<String> skills;
  final Value<bool> isSaved;
  const DbCandidateCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.email = const Value.absent(),
    this.position = const Value.absent(),
    this.skills = const Value.absent(),
    this.isSaved = const Value.absent(),
  });
  DbCandidateCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String email,
    required String position,
    required String skills,
    required bool isSaved,
  })  : name = Value(name),
        email = Value(email),
        position = Value(position),
        skills = Value(skills),
        isSaved = Value(isSaved);
  static Insertable<DbCandidateData> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? email,
    Expression<String>? position,
    Expression<String>? skills,
    Expression<bool>? isSaved,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (email != null) 'email': email,
      if (position != null) 'position': position,
      if (skills != null) 'skills': skills,
      if (isSaved != null) 'is_saved': isSaved,
    });
  }

  DbCandidateCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String>? email,
      Value<String>? position,
      Value<String>? skills,
      Value<bool>? isSaved}) {
    return DbCandidateCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
      position: position ?? this.position,
      skills: skills ?? this.skills,
      isSaved: isSaved ?? this.isSaved,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (email.present) {
      map['email'] = Variable<String>(email.value);
    }
    if (position.present) {
      map['position'] = Variable<String>(position.value);
    }
    if (skills.present) {
      map['skills'] = Variable<String>(skills.value);
    }
    if (isSaved.present) {
      map['is_saved'] = Variable<bool>(isSaved.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DbCandidateCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('email: $email, ')
          ..write('position: $position, ')
          ..write('skills: $skills, ')
          ..write('isSaved: $isSaved')
          ..write(')'))
        .toString();
  }
}

class $DbApplicationTable extends DbApplication
    with TableInfo<$DbApplicationTable, DbApplicationData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DbApplicationTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _jobIdMeta = const VerificationMeta('jobId');
  @override
  late final GeneratedColumn<int> jobId = GeneratedColumn<int>(
      'job_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _jobTitleMeta =
      const VerificationMeta('jobTitle');
  @override
  late final GeneratedColumn<String> jobTitle = GeneratedColumn<String>(
      'job_title', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _companyMeta =
      const VerificationMeta('company');
  @override
  late final GeneratedColumn<String> company = GeneratedColumn<String>(
      'company', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _appliedAtMeta =
      const VerificationMeta('appliedAt');
  @override
  late final GeneratedColumn<String> appliedAt = GeneratedColumn<String>(
      'applied_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns =>
      [id, jobId, jobTitle, company, status, appliedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'db_application';
  @override
  VerificationContext validateIntegrity(Insertable<DbApplicationData> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('job_id')) {
      context.handle(
          _jobIdMeta, jobId.isAcceptableOrUnknown(data['job_id']!, _jobIdMeta));
    } else if (isInserting) {
      context.missing(_jobIdMeta);
    }
    if (data.containsKey('job_title')) {
      context.handle(_jobTitleMeta,
          jobTitle.isAcceptableOrUnknown(data['job_title']!, _jobTitleMeta));
    } else if (isInserting) {
      context.missing(_jobTitleMeta);
    }
    if (data.containsKey('company')) {
      context.handle(_companyMeta,
          company.isAcceptableOrUnknown(data['company']!, _companyMeta));
    } else if (isInserting) {
      context.missing(_companyMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('applied_at')) {
      context.handle(_appliedAtMeta,
          appliedAt.isAcceptableOrUnknown(data['applied_at']!, _appliedAtMeta));
    } else if (isInserting) {
      context.missing(_appliedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DbApplicationData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DbApplicationData(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      jobId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}job_id'])!,
      jobTitle: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}job_title'])!,
      company: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}company'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      appliedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}applied_at'])!,
    );
  }

  @override
  $DbApplicationTable createAlias(String alias) {
    return $DbApplicationTable(attachedDatabase, alias);
  }
}

class DbApplicationData extends DataClass
    implements Insertable<DbApplicationData> {
  final int id;
  final int jobId;
  final String jobTitle;
  final String company;
  final String status;
  final String appliedAt;
  const DbApplicationData(
      {required this.id,
      required this.jobId,
      required this.jobTitle,
      required this.company,
      required this.status,
      required this.appliedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['job_id'] = Variable<int>(jobId);
    map['job_title'] = Variable<String>(jobTitle);
    map['company'] = Variable<String>(company);
    map['status'] = Variable<String>(status);
    map['applied_at'] = Variable<String>(appliedAt);
    return map;
  }

  DbApplicationCompanion toCompanion(bool nullToAbsent) {
    return DbApplicationCompanion(
      id: Value(id),
      jobId: Value(jobId),
      jobTitle: Value(jobTitle),
      company: Value(company),
      status: Value(status),
      appliedAt: Value(appliedAt),
    );
  }

  factory DbApplicationData.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DbApplicationData(
      id: serializer.fromJson<int>(json['id']),
      jobId: serializer.fromJson<int>(json['jobId']),
      jobTitle: serializer.fromJson<String>(json['jobTitle']),
      company: serializer.fromJson<String>(json['company']),
      status: serializer.fromJson<String>(json['status']),
      appliedAt: serializer.fromJson<String>(json['appliedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'jobId': serializer.toJson<int>(jobId),
      'jobTitle': serializer.toJson<String>(jobTitle),
      'company': serializer.toJson<String>(company),
      'status': serializer.toJson<String>(status),
      'appliedAt': serializer.toJson<String>(appliedAt),
    };
  }

  DbApplicationData copyWith(
          {int? id,
          int? jobId,
          String? jobTitle,
          String? company,
          String? status,
          String? appliedAt}) =>
      DbApplicationData(
        id: id ?? this.id,
        jobId: jobId ?? this.jobId,
        jobTitle: jobTitle ?? this.jobTitle,
        company: company ?? this.company,
        status: status ?? this.status,
        appliedAt: appliedAt ?? this.appliedAt,
      );
  DbApplicationData copyWithCompanion(DbApplicationCompanion data) {
    return DbApplicationData(
      id: data.id.present ? data.id.value : this.id,
      jobId: data.jobId.present ? data.jobId.value : this.jobId,
      jobTitle: data.jobTitle.present ? data.jobTitle.value : this.jobTitle,
      company: data.company.present ? data.company.value : this.company,
      status: data.status.present ? data.status.value : this.status,
      appliedAt: data.appliedAt.present ? data.appliedAt.value : this.appliedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DbApplicationData(')
          ..write('id: $id, ')
          ..write('jobId: $jobId, ')
          ..write('jobTitle: $jobTitle, ')
          ..write('company: $company, ')
          ..write('status: $status, ')
          ..write('appliedAt: $appliedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, jobId, jobTitle, company, status, appliedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DbApplicationData &&
          other.id == this.id &&
          other.jobId == this.jobId &&
          other.jobTitle == this.jobTitle &&
          other.company == this.company &&
          other.status == this.status &&
          other.appliedAt == this.appliedAt);
}

class DbApplicationCompanion extends UpdateCompanion<DbApplicationData> {
  final Value<int> id;
  final Value<int> jobId;
  final Value<String> jobTitle;
  final Value<String> company;
  final Value<String> status;
  final Value<String> appliedAt;
  const DbApplicationCompanion({
    this.id = const Value.absent(),
    this.jobId = const Value.absent(),
    this.jobTitle = const Value.absent(),
    this.company = const Value.absent(),
    this.status = const Value.absent(),
    this.appliedAt = const Value.absent(),
  });
  DbApplicationCompanion.insert({
    this.id = const Value.absent(),
    required int jobId,
    required String jobTitle,
    required String company,
    required String status,
    required String appliedAt,
  })  : jobId = Value(jobId),
        jobTitle = Value(jobTitle),
        company = Value(company),
        status = Value(status),
        appliedAt = Value(appliedAt);
  static Insertable<DbApplicationData> custom({
    Expression<int>? id,
    Expression<int>? jobId,
    Expression<String>? jobTitle,
    Expression<String>? company,
    Expression<String>? status,
    Expression<String>? appliedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (jobId != null) 'job_id': jobId,
      if (jobTitle != null) 'job_title': jobTitle,
      if (company != null) 'company': company,
      if (status != null) 'status': status,
      if (appliedAt != null) 'applied_at': appliedAt,
    });
  }

  DbApplicationCompanion copyWith(
      {Value<int>? id,
      Value<int>? jobId,
      Value<String>? jobTitle,
      Value<String>? company,
      Value<String>? status,
      Value<String>? appliedAt}) {
    return DbApplicationCompanion(
      id: id ?? this.id,
      jobId: jobId ?? this.jobId,
      jobTitle: jobTitle ?? this.jobTitle,
      company: company ?? this.company,
      status: status ?? this.status,
      appliedAt: appliedAt ?? this.appliedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (jobId.present) {
      map['job_id'] = Variable<int>(jobId.value);
    }
    if (jobTitle.present) {
      map['job_title'] = Variable<String>(jobTitle.value);
    }
    if (company.present) {
      map['company'] = Variable<String>(company.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (appliedAt.present) {
      map['applied_at'] = Variable<String>(appliedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DbApplicationCompanion(')
          ..write('id: $id, ')
          ..write('jobId: $jobId, ')
          ..write('jobTitle: $jobTitle, ')
          ..write('company: $company, ')
          ..write('status: $status, ')
          ..write('appliedAt: $appliedAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$HeadhunterDatabase extends GeneratedDatabase {
  _$HeadhunterDatabase(QueryExecutor e) : super(e);
  $HeadhunterDatabaseManager get managers => $HeadhunterDatabaseManager(this);
  late final $DbJobTable dbJob = $DbJobTable(this);
  late final $DbCandidateTable dbCandidate = $DbCandidateTable(this);
  late final $DbApplicationTable dbApplication = $DbApplicationTable(this);
  late final JobDao jobDao = JobDao(this as HeadhunterDatabase);
  late final CandidateDao candidateDao =
      CandidateDao(this as HeadhunterDatabase);
  late final ApplicationDao applicationDao =
      ApplicationDao(this as HeadhunterDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities =>
      [dbJob, dbCandidate, dbApplication];
}

typedef $$DbJobTableCreateCompanionBuilder = DbJobCompanion Function({
  Value<int> id,
  required String title,
  required String company,
  required String location,
  required String description,
  required String salary,
  required bool isBookmarked,
  Value<String?> appliedAt,
});
typedef $$DbJobTableUpdateCompanionBuilder = DbJobCompanion Function({
  Value<int> id,
  Value<String> title,
  Value<String> company,
  Value<String> location,
  Value<String> description,
  Value<String> salary,
  Value<bool> isBookmarked,
  Value<String?> appliedAt,
});

class $$DbJobTableTableManager extends RootTableManager<
    _$HeadhunterDatabase,
    $DbJobTable,
    DbJobData,
    $$DbJobTableFilterComposer,
    $$DbJobTableOrderingComposer,
    $$DbJobTableCreateCompanionBuilder,
    $$DbJobTableUpdateCompanionBuilder> {
  $$DbJobTableTableManager(_$HeadhunterDatabase db, $DbJobTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$DbJobTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$DbJobTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<String> company = const Value.absent(),
            Value<String> location = const Value.absent(),
            Value<String> description = const Value.absent(),
            Value<String> salary = const Value.absent(),
            Value<bool> isBookmarked = const Value.absent(),
            Value<String?> appliedAt = const Value.absent(),
          }) =>
              DbJobCompanion(
            id: id,
            title: title,
            company: company,
            location: location,
            description: description,
            salary: salary,
            isBookmarked: isBookmarked,
            appliedAt: appliedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String title,
            required String company,
            required String location,
            required String description,
            required String salary,
            required bool isBookmarked,
            Value<String?> appliedAt = const Value.absent(),
          }) =>
              DbJobCompanion.insert(
            id: id,
            title: title,
            company: company,
            location: location,
            description: description,
            salary: salary,
            isBookmarked: isBookmarked,
            appliedAt: appliedAt,
          ),
        ));
}

class $$DbJobTableFilterComposer
    extends FilterComposer<_$HeadhunterDatabase, $DbJobTable> {
  $$DbJobTableFilterComposer(super.$state);
  ColumnFilters<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get title => $state.composableBuilder(
      column: $state.table.title,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get company => $state.composableBuilder(
      column: $state.table.company,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get location => $state.composableBuilder(
      column: $state.table.location,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get description => $state.composableBuilder(
      column: $state.table.description,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get salary => $state.composableBuilder(
      column: $state.table.salary,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<bool> get isBookmarked => $state.composableBuilder(
      column: $state.table.isBookmarked,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get appliedAt => $state.composableBuilder(
      column: $state.table.appliedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));
}

class $$DbJobTableOrderingComposer
    extends OrderingComposer<_$HeadhunterDatabase, $DbJobTable> {
  $$DbJobTableOrderingComposer(super.$state);
  ColumnOrderings<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get title => $state.composableBuilder(
      column: $state.table.title,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get company => $state.composableBuilder(
      column: $state.table.company,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get location => $state.composableBuilder(
      column: $state.table.location,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get description => $state.composableBuilder(
      column: $state.table.description,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get salary => $state.composableBuilder(
      column: $state.table.salary,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<bool> get isBookmarked => $state.composableBuilder(
      column: $state.table.isBookmarked,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get appliedAt => $state.composableBuilder(
      column: $state.table.appliedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));
}

typedef $$DbCandidateTableCreateCompanionBuilder = DbCandidateCompanion
    Function({
  Value<int> id,
  required String name,
  required String email,
  required String position,
  required String skills,
  required bool isSaved,
});
typedef $$DbCandidateTableUpdateCompanionBuilder = DbCandidateCompanion
    Function({
  Value<int> id,
  Value<String> name,
  Value<String> email,
  Value<String> position,
  Value<String> skills,
  Value<bool> isSaved,
});

class $$DbCandidateTableTableManager extends RootTableManager<
    _$HeadhunterDatabase,
    $DbCandidateTable,
    DbCandidateData,
    $$DbCandidateTableFilterComposer,
    $$DbCandidateTableOrderingComposer,
    $$DbCandidateTableCreateCompanionBuilder,
    $$DbCandidateTableUpdateCompanionBuilder> {
  $$DbCandidateTableTableManager(
      _$HeadhunterDatabase db, $DbCandidateTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$DbCandidateTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$DbCandidateTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> email = const Value.absent(),
            Value<String> position = const Value.absent(),
            Value<String> skills = const Value.absent(),
            Value<bool> isSaved = const Value.absent(),
          }) =>
              DbCandidateCompanion(
            id: id,
            name: name,
            email: email,
            position: position,
            skills: skills,
            isSaved: isSaved,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            required String email,
            required String position,
            required String skills,
            required bool isSaved,
          }) =>
              DbCandidateCompanion.insert(
            id: id,
            name: name,
            email: email,
            position: position,
            skills: skills,
            isSaved: isSaved,
          ),
        ));
}

class $$DbCandidateTableFilterComposer
    extends FilterComposer<_$HeadhunterDatabase, $DbCandidateTable> {
  $$DbCandidateTableFilterComposer(super.$state);
  ColumnFilters<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get name => $state.composableBuilder(
      column: $state.table.name,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get email => $state.composableBuilder(
      column: $state.table.email,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get position => $state.composableBuilder(
      column: $state.table.position,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get skills => $state.composableBuilder(
      column: $state.table.skills,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<bool> get isSaved => $state.composableBuilder(
      column: $state.table.isSaved,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));
}

class $$DbCandidateTableOrderingComposer
    extends OrderingComposer<_$HeadhunterDatabase, $DbCandidateTable> {
  $$DbCandidateTableOrderingComposer(super.$state);
  ColumnOrderings<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get name => $state.composableBuilder(
      column: $state.table.name,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get email => $state.composableBuilder(
      column: $state.table.email,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get position => $state.composableBuilder(
      column: $state.table.position,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get skills => $state.composableBuilder(
      column: $state.table.skills,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<bool> get isSaved => $state.composableBuilder(
      column: $state.table.isSaved,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));
}

typedef $$DbApplicationTableCreateCompanionBuilder = DbApplicationCompanion
    Function({
  Value<int> id,
  required int jobId,
  required String jobTitle,
  required String company,
  required String status,
  required String appliedAt,
});
typedef $$DbApplicationTableUpdateCompanionBuilder = DbApplicationCompanion
    Function({
  Value<int> id,
  Value<int> jobId,
  Value<String> jobTitle,
  Value<String> company,
  Value<String> status,
  Value<String> appliedAt,
});

class $$DbApplicationTableTableManager extends RootTableManager<
    _$HeadhunterDatabase,
    $DbApplicationTable,
    DbApplicationData,
    $$DbApplicationTableFilterComposer,
    $$DbApplicationTableOrderingComposer,
    $$DbApplicationTableCreateCompanionBuilder,
    $$DbApplicationTableUpdateCompanionBuilder> {
  $$DbApplicationTableTableManager(
      _$HeadhunterDatabase db, $DbApplicationTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          filteringComposer:
              $$DbApplicationTableFilterComposer(ComposerState(db, table)),
          orderingComposer:
              $$DbApplicationTableOrderingComposer(ComposerState(db, table)),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> jobId = const Value.absent(),
            Value<String> jobTitle = const Value.absent(),
            Value<String> company = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String> appliedAt = const Value.absent(),
          }) =>
              DbApplicationCompanion(
            id: id,
            jobId: jobId,
            jobTitle: jobTitle,
            company: company,
            status: status,
            appliedAt: appliedAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int jobId,
            required String jobTitle,
            required String company,
            required String status,
            required String appliedAt,
          }) =>
              DbApplicationCompanion.insert(
            id: id,
            jobId: jobId,
            jobTitle: jobTitle,
            company: company,
            status: status,
            appliedAt: appliedAt,
          ),
        ));
}

class $$DbApplicationTableFilterComposer
    extends FilterComposer<_$HeadhunterDatabase, $DbApplicationTable> {
  $$DbApplicationTableFilterComposer(super.$state);
  ColumnFilters<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<int> get jobId => $state.composableBuilder(
      column: $state.table.jobId,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get jobTitle => $state.composableBuilder(
      column: $state.table.jobTitle,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get company => $state.composableBuilder(
      column: $state.table.company,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get status => $state.composableBuilder(
      column: $state.table.status,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));

  ColumnFilters<String> get appliedAt => $state.composableBuilder(
      column: $state.table.appliedAt,
      builder: (column, joinBuilders) =>
          ColumnFilters(column, joinBuilders: joinBuilders));
}

class $$DbApplicationTableOrderingComposer
    extends OrderingComposer<_$HeadhunterDatabase, $DbApplicationTable> {
  $$DbApplicationTableOrderingComposer(super.$state);
  ColumnOrderings<int> get id => $state.composableBuilder(
      column: $state.table.id,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<int> get jobId => $state.composableBuilder(
      column: $state.table.jobId,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get jobTitle => $state.composableBuilder(
      column: $state.table.jobTitle,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get company => $state.composableBuilder(
      column: $state.table.company,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get status => $state.composableBuilder(
      column: $state.table.status,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));

  ColumnOrderings<String> get appliedAt => $state.composableBuilder(
      column: $state.table.appliedAt,
      builder: (column, joinBuilders) =>
          ColumnOrderings(column, joinBuilders: joinBuilders));
}

class $HeadhunterDatabaseManager {
  final _$HeadhunterDatabase _db;
  $HeadhunterDatabaseManager(this._db);
  $$DbJobTableTableManager get dbJob =>
      $$DbJobTableTableManager(_db, _db.dbJob);
  $$DbCandidateTableTableManager get dbCandidate =>
      $$DbCandidateTableTableManager(_db, _db.dbCandidate);
  $$DbApplicationTableTableManager get dbApplication =>
      $$DbApplicationTableTableManager(_db, _db.dbApplication);
}

mixin _$JobDaoMixin on DatabaseAccessor<HeadhunterDatabase> {
  $DbJobTable get dbJob => attachedDatabase.dbJob;
}
mixin _$CandidateDaoMixin on DatabaseAccessor<HeadhunterDatabase> {
  $DbCandidateTable get dbCandidate => attachedDatabase.dbCandidate;
}
mixin _$ApplicationDaoMixin on DatabaseAccessor<HeadhunterDatabase> {
  $DbApplicationTable get dbApplication => attachedDatabase.dbApplication;
}
