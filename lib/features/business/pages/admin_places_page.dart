import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../../models/admin_place.dart';
import '../../../models/destination.dart';
import '../../../models/destination_area.dart';
import '../../../models/experience_options.dart';
import '../../../repositories/destination_repository.dart';
import '../../../services/firebase_admin_places_service.dart';
import '../../../shared/utils/photo_files.dart';

/// Admin only: add and manage public places that have no business account.
class AdminPlacesPage extends StatefulWidget {
  const AdminPlacesPage({super.key});

  @override
  State<AdminPlacesPage> createState() => _AdminPlacesPageState();
}

class _AdminPlacesPageState extends State<AdminPlacesPage> {
  Future<void> _addStarters() async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final added = await context.read<FirebaseAdminPlacesService>().addNassauStarters();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            added == 0
                ? 'The Nassau starter places are already added.'
                : 'Added $added Nassau places as drafts. Add photos, then publish.',
          ),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not add the starter places.')),
      );
    }
  }

  void _open(AdminPlace? place) => Navigator.push(
    context,
    MaterialPageRoute(builder: (_) => AdminPlaceEditor(place: place)),
  );

  @override
  Widget build(BuildContext context) {
    final service = context.read<FirebaseAdminPlacesService>();
    return Scaffold(
      appBar: AppBar(
        title: const Text('Places'),
        actions: [
          PopupMenuButton<String>(
            onSelected: (_) => _addStarters(),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'nassau', child: Text('Add Nassau starter places')),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _open(null),
        icon: const Icon(Icons.add),
        label: const Text('Add place'),
      ),
      body: StreamBuilder<List<AdminPlace>>(
        stream: service.watchPlaces(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Could not load places.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final places = snapshot.data!;
          if (places.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'No places yet. Add one, or load the Nassau starter set as drafts.',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _addStarters,
                      child: const Text('Add Nassau starter places'),
                    ),
                  ],
                ),
              ),
            );
          }
          final drafts = places.where((p) => !p.published).length;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
            children: [
              Text(
                '${places.length} places, $drafts draft${drafts == 1 ? '' : 's'}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 8),
              for (final place in places)
                Card(
                  child: ListTile(
                    leading: place.imageUrl.isEmpty
                        ? const CircleAvatar(child: Icon(Icons.image_not_supported_outlined))
                        : CircleAvatar(backgroundImage: NetworkImage(place.imageUrl)),
                    title: Text(place.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: Text(
                      [place.category, place.location].where((s) => s.isNotEmpty).join(' · '),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Chip(
                      label: Text(place.published ? 'Live' : 'Draft'),
                      visualDensity: VisualDensity.compact,
                    ),
                    onTap: () => _open(place),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// Add or edit one place.
class AdminPlaceEditor extends StatefulWidget {
  const AdminPlaceEditor({super.key, this.place});

  final AdminPlace? place;

  @override
  State<AdminPlaceEditor> createState() => _AdminPlaceEditorState();
}

class _AdminPlaceEditorState extends State<AdminPlaceEditor> {
  late final String _id;
  final _title = TextEditingController();
  final _address = TextEditingController();
  final _phone = TextEditingController();
  final _whatsapp = TextEditingController();
  final _instagram = TextEditingController();
  final _website = TextEditingController();
  final _hours = TextEditingController();
  final _description = TextEditingController();
  final _why = TextEditingController();
  final _lat = TextEditingController();
  final _lng = TextEditingController();

  String _category = 'Activities';
  List<String> _subcategories = [];
  List<String> _perfectFor = [];
  String _price = '';
  String? _destinationId;
  String? _areaId;
  List<String> _photos = [];
  bool _published = false;
  bool _busy = false;
  String? _error;

  bool get _isNew => widget.place == null;

  @override
  void initState() {
    super.initState();
    final place = widget.place;
    _id = place?.id ?? context.read<FirebaseAdminPlacesService>().newId();
    if (place != null) {
      _title.text = place.title;
      _address.text = place.address;
      _phone.text = place.phone;
      _whatsapp.text = place.whatsapp;
      _instagram.text = place.instagram;
      _website.text = place.website;
      _hours.text = place.hours;
      _description.text = place.description;
      _why.text = place.whyYoullLoveIt;
      _lat.text = place.latitude?.toString() ?? '';
      _lng.text = place.longitude?.toString() ?? '';
      _category = placeCategories.contains(place.category) ? place.category : 'Other';
      _subcategories = [...place.subcategories];
      _perfectFor = [...place.perfectFor];
      _price = place.price;
      _destinationId = place.destinationId;
      _areaId = place.areaId;
      _photos = [if (place.imageUrl.isNotEmpty) place.imageUrl, ...place.gallery];
      _published = place.published;
    } else {
      _destinationId = context.read<DestinationRepository>().getAll().first.id;
    }
  }

  @override
  void dispose() {
    for (final c in [_title, _address, _phone, _whatsapp, _instagram, _website, _hours, _description, _why, _lat, _lng]) {
      c.dispose();
    }
    super.dispose();
  }

  AdminPlace? _build({required bool published}) {
    final destinations = context.read<DestinationRepository>();
    final destination = destinations.getAll().firstWhere(
      (d) => d.id == _destinationId,
      orElse: () => destinations.getAll().first,
    );
    DestinationArea? area;
    for (final a in destinations.getAreasForDestination(destination.id)) {
      if (a.id == _areaId) area = a;
    }
    final lat = double.tryParse(_lat.text.trim());
    final lng = double.tryParse(_lng.text.trim());
    if ((_lat.text.trim().isNotEmpty && lat == null) ||
        (_lng.text.trim().isNotEmpty && lng == null)) {
      setState(() => _error = 'Latitude and longitude must be numbers.');
      return null;
    }
    return AdminPlace(
      id: _id,
      title: _title.text,
      category: _category,
      subcategories: _subcategories,
      destinationId: destination.id,
      destination: destination.name,
      areaId: area?.id,
      location: area?.name ?? destination.name,
      address: _address.text,
      phone: _phone.text,
      whatsapp: _whatsapp.text,
      instagram: _instagram.text,
      website: _website.text,
      hours: _hours.text,
      price: _price,
      description: _description.text,
      whyYoullLoveIt: _why.text,
      perfectFor: _perfectFor,
      imageUrl: _photos.isEmpty ? '' : _photos.first,
      gallery: _photos.length > 1 ? _photos.sublist(1) : const [],
      latitude: lat,
      longitude: lng,
      published: published,
    );
  }

  Future<void> _save({required bool published}) async {
    final place = _build(published: published);
    if (place == null) return;
    final service = context.read<FirebaseAdminPlacesService>();
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await service.save(place);
      messenger.showSnackBar(
        SnackBar(
          content: Text(published ? '${place.title} is live.' : '${place.title} saved as a draft.'),
        ),
      );
      navigator.pop();
    } on StateError catch (error) {
      if (mounted) setState(() => _error = error.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not save. Try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _delete() async {
    final service = context.read<FirebaseAdminPlacesService>();
    final navigator = Navigator.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this place?'),
        content: const Text('It is removed from the app for everyone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await service.delete(_id);
      navigator.pop();
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not delete. Try again.');
    }
  }

  Future<void> _addPhotos() async {
    final remaining = maxExperiencePhotos - _photos.length;
    if (remaining <= 0 || _busy) return;
    final service = context.read<FirebaseAdminPlacesService>();
    List<XFile> picked;
    try {
      picked = remaining >= 2
          ? await ImagePicker().pickMultiImage(maxWidth: 1920, imageQuality: 85, limit: remaining)
          : [
              ?await ImagePicker().pickImage(
                source: ImageSource.gallery,
                maxWidth: 1920,
                imageQuality: 85,
              ),
            ];
    } catch (_) {
      setState(() => _error = 'Could not open your photos.');
      return;
    }
    if (picked.isEmpty || !mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    for (final file in picked.take(remaining)) {
      try {
        final url = await service.uploadPhoto(
          placeId: _id,
          bytes: await file.readAsBytes(),
          fileName: file.name,
        );
        if (!mounted) return;
        setState(() => _photos = [..._photos, url]);
      } on StateError catch (error) {
        if (mounted) setState(() => _error = error.message);
      } catch (_) {
        if (mounted) setState(() => _error = 'Could not upload a photo.');
      }
    }
    if (mounted) setState(() => _busy = false);
  }

  void _toggle(List<String> list, String value, int max) {
    setState(() {
      if (list.contains(value)) {
        list.remove(value);
      } else if (list.length < max) {
        list.add(value);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final repo = context.read<DestinationRepository>();
    final destinations = repo.getAll();
    final areas = _destinationId == null
        ? <DestinationArea>[]
        : repo.getAreasForDestination(_destinationId!);
    final areaValue = areas.any((a) => a.id == _areaId) ? _areaId : null;
    return Scaffold(
      appBar: AppBar(title: Text(_isNew ? 'Add place' : 'Edit place')),
      body: AbsorbPointer(
        absorbing: _busy,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextField(
              controller: _title,
              maxLength: AdminPlace.titleMax,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(labelText: 'Category'),
              items: [
                for (final c in placeCategories) DropdownMenuItem(value: c, child: Text(c)),
              ],
              onChanged: (value) => setState(() {
                _category = value ?? _category;
              }),
            ),
            const SizedBox(height: 12),
            Text('Types (up to $maxSubcategories)', style: Theme.of(context).textTheme.labelLarge),
            Wrap(
              spacing: 8,
              children: [
                for (final option in subcategoryChoices(_category, current: _subcategories))
                  FilterChip(
                    label: Text(option),
                    selected: _subcategories.contains(option),
                    onSelected: (_) => _toggle(_subcategories, option, maxSubcategories),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _destinationId,
              decoration: const InputDecoration(labelText: 'Destination'),
              items: [
                for (final Destination d in destinations)
                  DropdownMenuItem(value: d.id, child: Text(d.name)),
              ],
              onChanged: (value) => setState(() {
                _destinationId = value;
                _areaId = null;
              }),
            ),
            DropdownButtonFormField<String>(
              initialValue: areaValue,
              decoration: const InputDecoration(labelText: 'Area'),
              items: [for (final a in areas) DropdownMenuItem(value: a.id, child: Text(a.name))],
              onChanged: (value) => setState(() => _areaId = value),
            ),
            const SizedBox(height: 12),
            Text('Photos (first is the cover)', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < _photos.length; i++)
                  Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(_photos[i], width: 90, height: 90, fit: BoxFit.cover),
                      ),
                      Positioned(
                        right: 0,
                        top: 0,
                        child: InkWell(
                          onTap: () => setState(() => _photos = [..._photos]..removeAt(i)),
                          child: const CircleAvatar(
                            radius: 12,
                            child: Icon(Icons.close, size: 14),
                          ),
                        ),
                      ),
                    ],
                  ),
                if (_photos.length < maxExperiencePhotos)
                  OutlinedButton.icon(
                    onPressed: _addPhotos,
                    icon: const Icon(Icons.add_photo_alternate_outlined),
                    label: const Text('Add photo'),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Only use photos you own or have permission to use.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            TextField(
              controller: _description,
              maxLines: 4,
              maxLength: AdminPlace.descriptionMax,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            TextField(
              controller: _why,
              maxLines: 2,
              maxLength: whyYoullLoveItMax,
              decoration: const InputDecoration(labelText: "Why you'll love it"),
            ),
            Text('Perfect for (up to $maxTagChoices)', style: Theme.of(context).textTheme.labelLarge),
            Wrap(
              spacing: 8,
              children: [
                for (final option in perfectForOptions)
                  FilterChip(
                    label: Text(option),
                    selected: _perfectFor.contains(option),
                    onSelected: (_) => _toggle(_perfectFor, option, maxTagChoices),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [
                for (final level in priceLevels)
                  ChoiceChip(
                    label: Text(level),
                    selected: _price == level,
                    onSelected: (on) => setState(() => _price = on ? level : ''),
                  ),
              ],
            ),
            TextField(controller: _address, decoration: const InputDecoration(labelText: 'Address')),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(labelText: 'Phone'),
            ),
            TextField(
              controller: _whatsapp,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'WhatsApp (with country code)',
                hintText: '+1 242 555 1234',
              ),
            ),
            TextField(
              controller: _instagram,
              decoration: const InputDecoration(
                labelText: 'Instagram',
                hintText: '@yourplace or profile link',
              ),
            ),
            TextField(
              controller: _website,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(labelText: 'Website'),
            ),
            TextField(controller: _hours, decoration: const InputDecoration(labelText: 'Hours')),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _lat,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    decoration: const InputDecoration(labelText: 'Latitude'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _lng,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true, signed: true),
                    decoration: const InputDecoration(labelText: 'Longitude'),
                  ),
                ),
              ],
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(_error!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
            const SizedBox(height: 16),
            if (_busy) const LinearProgressIndicator(),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton(
                  onPressed: _busy ? null : () => _save(published: true),
                  child: Text(_published ? 'Save changes' : 'Publish'),
                ),
                OutlinedButton(
                  onPressed: _busy ? null : () => _save(published: false),
                  child: Text(_published ? 'Unpublish' : 'Save draft'),
                ),
                if (!_isNew)
                  TextButton(
                    onPressed: _busy ? null : _delete,
                    child: const Text('Delete'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
