import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart'
    show TargetPlatform, debugPrint, defaultTargetPlatform, kDebugMode, kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';

import '../../../../core/formatting/formatters.dart';
import '../../../../core/network/api_exception.dart';
import '../../../../core/theme/finmate_tokens.dart';
import '../../../../core/widgets/finmate_content_surface.dart';
import '../../../accounts/data/models/account.dart';
import '../../../accounts/presentation/widgets/account_widgets.dart';
import '../../../categories/data/models/category.dart';
import '../../data/models/scan_draft.dart';
import '../../data/models/transaction_filter.dart';
import '../../data/models/transaction.dart';
import '../../data/scan_image.dart';
import '../../data/scan_repository.dart';
import '../providers/transactions_controller.dart';
import '../widgets/transaction_widgets.dart';

class TransactionFormScreen extends ConsumerStatefulWidget {
  const TransactionFormScreen({
    this.transaction,
    this.imagePicker,
    this.initialScanImage,
    super.key,
  });
  final Transaction? transaction;
  final ImagePicker? imagePicker;
  final ScanImage? initialScanImage;
  @override
  ConsumerState<TransactionFormScreen> createState() =>
      _TransactionFormScreenState();
}

class _TransactionFormScreenState extends ConsumerState<TransactionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _amount;
  late final TextEditingController _note;
  late final TextEditingController _location;
  late final TextEditingController _image;
  bool _optionalOpen = false;
  ScanImage? _scanImage;
  bool _scanning = false;
  String? _scanMessage;
  int _scanGeneration = 0;
  CancelToken? _scanCancel;
  bool _typeTouched = false;
  bool _dateTouched = false;
  bool _requiresTypeSelection = false;
  bool _requiresDateSelection = false;
  int _imageGeneration = 0;

  @override
  void initState() {
    super.initState();
    _scanImage = widget.initialScanImage;
    final initial = widget.transaction == null
        ? TransactionDraft(date: DateTime.now())
        : TransactionDraft.fromTransaction(widget.transaction!);
    Future.microtask(() {
      if (mounted) {
        ref.read(transactionMutationProvider.notifier).updateDraft(initial);
      }
    });
    _amount = TextEditingController(text: initial.amount);
    _note = TextEditingController(text: initial.note);
    _location = TextEditingController(text: initial.location);
    _image = TextEditingController(text: initial.image);
    _optionalOpen = initial.location.isNotEmpty || initial.image.isNotEmpty;
    if (widget.transaction == null &&
        widget.initialScanImage == null &&
        !kIsWeb &&
        defaultTargetPlatform == TargetPlatform.android) {
      _recoverLostImage();
    }
  }

  @override
  void dispose() {
    _invalidateScan();
    _imageGeneration++;
    _scanImage = null;
    _amount.dispose();
    _note.dispose();
    _location.dispose();
    _image.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(covariant TransactionFormScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.transaction?.id != widget.transaction?.id) {
      _invalidateScan();
      _imageGeneration++;
      _scanImage = null;
      _scanning = false;
      _scanMessage = null;
    }
  }

  void _invalidateScan() {
    _scanGeneration++;
    _scanCancel?.cancel();
    _scanCancel = null;
  }

  Future<void> _chooseImage() async {
    final imageGeneration = ++_imageGeneration;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Chụp ảnh'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Chọn từ thư viện'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null) return;
    try {
      final picked = await (widget.imagePicker ?? ImagePicker()).pickImage(
        source: source,
      );
      if (picked == null || !mounted || imageGeneration != _imageGeneration) {
        return;
      }
      final processed = ScanImageProcessor.process(await picked.readAsBytes());
      if (!mounted || imageGeneration != _imageGeneration) return;
      _invalidateScan();
      setState(() {
        _scanImage = processed;
        _scanning = false;
        _scanMessage = null;
      });
    } catch (_) {
      if (mounted) {
        setState(
          () => _scanMessage = 'Không thể dùng ảnh này. Hãy chọn ảnh JPEG hoặc PNG rõ nét, tối đa 1 MB sau xử lý.',
        );
      }
    }
  }

  void _removeImage() {
    _imageGeneration++;
    _invalidateScan();
    setState(() {
      _scanImage = null;
      _scanning = false;
      _scanMessage = null;
    });
  }

  Future<void> _recoverLostImage() async {
    final imageGeneration = _imageGeneration;
    try {
      final response = await (widget.imagePicker ?? ImagePicker())
          .retrieveLostData();
      if (response.isEmpty || !mounted || imageGeneration != _imageGeneration) {
        return;
      }
      final file =
          response.file ??
          (response.files?.isNotEmpty == true ? response.files!.first : null);
      if (file == null) {
        setState(
          () => _scanMessage = 'Không khôi phục được ảnh. Hãy chọn lại ảnh.',
        );
        return;
      }
      final processed = ScanImageProcessor.process(await file.readAsBytes());
      if (!mounted ||
          imageGeneration != _imageGeneration ||
          _scanImage != null) {
        return;
      }
      setState(() {
        _scanImage = processed;
        _scanMessage = null;
      });
    } catch (_) {
      // Older test/plugin environments can have no recovery implementation.
      // Normal picker errors are shown when the user chooses an image again.
    }
  }

  Future<void> _scan(List<Category> categories) async {
    final image = _scanImage;
    if (_scanning || image == null) return;
    final before = ref.read(transactionMutationProvider).draft;
    final generation = ++_scanGeneration;
    final cancel = CancelToken();
    _scanCancel = cancel;
    setState(() {
      _scanning = true;
      _scanMessage = null;
    });
    try {
      final result = await ref
          .read(scanRepositoryProvider)
          .scan(image.bytes, image.filename, cancel);
      if (!mounted || generation != _scanGeneration) return;
      final current = ref.read(transactionMutationProvider).draft;
      var next = current;
      final scannedType = switch (result.type) {
        ScanTransactionType.income => TransactionType.income,
        ScanTransactionType.expense => TransactionType.expense,
        ScanTransactionType.unknown => null,
      };
      if (scannedType != null && !_typeTouched && current.type == before.type) {
        next = next.copyWith(
          type: scannedType,
          clearCategory: scannedType != current.type,
          clearDestination: scannedType != TransactionType.transfer,
        );
      }
      if (result.amount != null &&
          result.currency == 'VND' &&
          before.amount.trim().isEmpty &&
          current.amount == before.amount) {
        next = next.copyWith(amount: result.amount);
        _amount.text = result.amount!;
      }
      if (result.note != null &&
          before.note.trim().isEmpty &&
          current.note == before.note) {
        next = next.copyWith(note: result.note);
        _note.text = result.note!;
      }
      if (result.transactionDate != null &&
          !_dateTouched &&
          current.date == before.date) {
        next = next.copyWith(
          date: BusinessDate.displayDate(result.transactionDate!.toUtc()),
        );
      }
      final eligible = categories.where(
        (c) =>
            c.id == result.categoryId &&
            _eligibleCategory(c, categories) &&
            ((next.type == TransactionType.income &&
                    c.type == CategoryType.income) ||
                (next.type == TransactionType.expense &&
                    c.type == CategoryType.expense)),
      );
      if (eligible.isNotEmpty &&
          before.categoryId == null &&
          current.categoryId == before.categoryId &&
          scannedType != null &&
          next.type == scannedType) {
        next = next.copyWith(categoryId: result.categoryId);
      }
      if (kDebugMode) {
        debugPrint(
          'CP6 scan autofill: typeTouched=$_typeTouched, '
          'dateTouched=$_dateTouched, '
          'amountEmptyBefore=${before.amount.trim().isEmpty}, '
          'noteEmptyBefore=${before.note.trim().isEmpty}, '
          'amountUnchanged=${current.amount == before.amount}, '
          'noteUnchanged=${current.note == before.note}, '
          'dateUnchanged=${current.date == before.date}, '
          'categoryEligible=${eligible.isNotEmpty}, '
          'appliedType=${scannedType != null && next.type == scannedType}, '
          'appliedAmount=${next.amount != current.amount}, '
          'appliedNote=${next.note != current.note}, '
          'appliedDate=${next.date != current.date}, '
          'appliedCategory=${next.categoryId != current.categoryId}',
        );
      }
      ref.read(transactionMutationProvider.notifier).updateDraft(next);
      _requiresTypeSelection = result.type == ScanTransactionType.unknown;
      _requiresDateSelection = result.transactionDate == null && !_dateTouched;
      setState(
        () => _scanMessage = result.type == ScanTransactionType.unknown
            ? 'AI chưa xác định loại giao dịch. Hãy chọn loại và kiểm tra mọi thông tin trước khi lưu.'
            : result.observedDate != null && result.transactionDate == null
            ? 'Ảnh chỉ có ngày ${result.observedDate}; hãy tự xác nhận ngày giao dịch trước khi lưu.'
            : result.warnings.isNotEmpty || result.missingFields.isNotEmpty
            ? 'Đã điền phần thông tin đọc được. Hãy kiểm tra và bổ sung các mục còn thiếu.'
            : 'Đã điền gợi ý từ ảnh. Hãy kiểm tra trước khi lưu.',
      );
    } catch (error) {
      if (!mounted || generation != _scanGeneration) return;
      setState(() => _scanMessage = _scanErrorMessage(error));
    } finally {
      if (mounted && generation == _scanGeneration) {
        setState(() {
          _scanning = false;
          _scanCancel = null;
        });
      }
    }
  }

  String _scanErrorMessage(Object error) {
    if (error is ScanApiException) {
      if (error.timeout || error.statusCode == 504) {
        return 'Quét ảnh quá thời gian chờ. Hãy thử lại hoặc nhập thủ công.';
      }
      if (error.statusCode == 502) {
        return 'Dịch vụ AI trả kết quả không hợp lệ. Hãy thử lại sau.';
      }
      return 'Dịch vụ quét ảnh tạm thời không sẵn sàng. Hãy thử lại sau.';
    }
    if (error is UnauthorizedApiException) {
      return 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
    }
    if (error is ClientApiException && error.statusCode == 413) {
      return 'Ảnh quá lớn. Hãy chọn ảnh khác.';
    }
    if (error is ClientApiException && error.statusCode == 415) {
      return 'Chỉ hỗ trợ ảnh JPEG hoặc PNG.';
    }
    if (error is ValidationApiException) {
      return 'Không đọc được ảnh. Hãy chụp rõ hơn hoặc nhập thủ công.';
    }
    if (error is RateLimitApiException) {
      return 'Bạn đã quét quá nhiều lần. Vui lòng thử lại sau.';
    }
    if (error is NetworkApiException) {
      return 'Không có kết nối mạng. Kiểm tra kết nối rồi thử lại.';
    }
    if (error is ServerApiException) {
      return 'Dịch vụ quét ảnh tạm thời không sẵn sàng. Hãy thử lại sau.';
    }
    return 'Không thể quét ảnh. Bạn có thể thử lại hoặc nhập thủ công.';
  }

  @override
  Widget build(BuildContext context) {
    final mutation = ref.watch(transactionMutationProvider);
    final draft = mutation.draft;
    final lookups = ref.watch(transactionLookupsProvider);
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: FinMateColors.babyBlue,
      body: Column(
        children: [
          AccountsHeader(
            title: widget.transaction == null
                ? 'Add Transaction'
                : 'Edit Transaction',
            onBack: () => _returnFromForm(context),
          ),
          Expanded(
            child: FinMateContentSurface(
              child: lookups.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => TransactionStatePanel(
                  title: 'Unable to Load Form',
                  message: 'Accounts and categories could not be loaded.',
                  onRetry: () => ref.invalidate(transactionLookupsProvider),
                ),
                data: (values) => _form(
                  context,
                  draft,
                  mutation,
                  values.accounts.values.toList(),
                  values.categories.values.toList(),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _form(
    BuildContext context,
    TransactionDraft draft,
    TransactionMutationState mutation,
    List<Account> accounts,
    List<Category> categories,
  ) {
    final editing = widget.transaction != null;
    final fieldErrors = mutation.validationErrors;
    final typedCategories = categories
        .where(
          (c) => draft.type == TransactionType.income
              ? c.type == CategoryType.income
              : c.type == CategoryType.expense,
        )
        .toList();
    return Form(
      key: _formKey,
      child: ListView(
        key: const Key('transaction-form-scroll'),
        padding: const EdgeInsets.fromLTRB(23, 24, 23, 40),
        children: [
          if (editing)
            Container(
              key: const Key('transaction-type-read-only'),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: FinMateColors.lighterBlue,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                '${draft.type.wireValue} · Type Locked\nTransaction type cannot be changed after creation.',
              ),
            )
          else
            TransactionTypeBar(
              value: draft.type,
              onChanged: (type) {
                _typeTouched = true;
                _requiresTypeSelection = false;
                ref
                    .read(transactionMutationProvider.notifier)
                    .updateDraft(
                      draft.copyWith(
                        type: type,
                        clearCategory: true,
                        clearDestination: type != TransactionType.transfer,
                      ),
                    );
              },
            ),
          if (!editing && _requiresTypeSelection)
            TextButton.icon(
              key: const Key('scan-confirm-type'),
              onPressed: () => setState(() {
                _typeTouched = true;
                _requiresTypeSelection = false;
              }),
              icon: const Icon(Icons.check_circle_outline),
              label: Text('Xác nhận loại ${draft.type.wireValue}'),
            ),
          if (mutation.error != null) ...[
            const SizedBox(height: 12),
            Container(
              key: const Key('transaction-form-error'),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFFFE5E5),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Text(
                mutation.isOutcomeUnknown
                    ? 'The result is not confirmed. Refresh your transactions before submitting again.'
                    : (mutation.error as ApiException?)?.message ??
                          'Could not complete the request.',
              ),
            ),
          ],
          const SizedBox(height: 14),
          TransactionLabeledField(
            label: 'Amount',
            child: TextFormField(
              key: const Key('transaction-amount'),
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                hintText: '0',
                prefixText: '₫ ',
                errorText: _first(fieldErrors, 'amount'),
              ),
              validator: (v) =>
                  RegExp(r'^\d+(?:\.\d{1,2})?$').hasMatch(v?.trim() ?? '') &&
                      !_zero(v!)
                  ? null
                  : 'Enter a positive amount with up to 2 decimal places.',
              onChanged: (v) => _update(draft.copyWith(amount: v)),
            ),
          ),
          const SizedBox(height: 12),
          TransactionAccountDropdown(
            label: draft.type == TransactionType.income
                ? 'Receiving Account'
                : 'Source Account',
            accounts: accounts,
            value: draft.accountId,
            excludedId: draft.destinationAccountId,
            errorText: _first(fieldErrors, 'account_id'),
            onChanged: (v) => _update(
              draft.copyWith(
                accountId: v,
                clearDestination: v == draft.destinationAccountId,
              ),
            ),
          ),
          if (draft.type == TransactionType.transfer) ...[
            const SizedBox(height: 12),
            TransactionAccountDropdown(
              label: 'Destination Account',
              accounts: accounts,
              value: draft.destinationAccountId,
              excludedId: draft.accountId,
              errorText: _first(fieldErrors, 'destination_account_id'),
              onChanged: (v) => _update(
                draft.copyWith(
                  destinationAccountId: v,
                  clearDestination: v == null,
                ),
              ),
            ),
          ] else ...[
            const SizedBox(height: 12),
            TransactionCategoryDropdown(
              label: draft.type == TransactionType.income
                  ? 'Income Category'
                  : 'Expense Category',
              categories: typedCategories,
              value: draft.categoryId,
              errorText: _first(fieldErrors, 'category_id'),
              onChanged: (v) => _update(draft.copyWith(categoryId: v)),
            ),
          ],
          const SizedBox(height: 12),
          TransactionLabeledField(
            label: 'Transaction Date',
            child: InkWell(
              key: const Key('transaction-date'),
              onTap: () async {
                final selected = await showDatePicker(
                  context: context,
                  firstDate: DateTime(2000),
                  lastDate: DateTime(2100),
                  initialDate: draft.date ?? DateTime.now(),
                );
                if (selected != null) {
                  _dateTouched = true;
                  _requiresDateSelection = false;
                  _update(draft.copyWith(date: selected));
                }
              },
              child: InputDecorator(
                decoration: InputDecoration(
                  errorText: _first(fieldErrors, 'transaction_date'),
                  suffixIcon: const Icon(Icons.calendar_month),
                ),
                child: Text(
                  draft.date == null
                      ? 'Select a date'
                      : FinMateFormatters.date(draft.date!),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TransactionLabeledField(
            label: 'Note',
            child: TextFormField(
              key: const Key('transaction-note'),
              controller: _note,
              decoration: const InputDecoration(hintText: 'Enter note'),
              onChanged: (v) => _update(draft.copyWith(note: v)),
            ),
          ),
          if (!editing) ...[
            const SizedBox(height: 14),
            TransactionLabeledField(
              label: 'Ảnh chứng từ',
              child: Row(
                children: [
                  InkWell(
                    key: const Key('scan-camera'),
                    onTap: _chooseImage,
                    borderRadius: BorderRadius.circular(17),
                    child: Container(
                      width: 73,
                      height: 88,
                      decoration: BoxDecoration(
                        color: FinMateColors.lighterBlue,
                        border: Border.all(color: FinMateColors.babyBlue),
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgPicture.asset(
                            'assets/images/scan_camera.svg',
                            width: 22.8333,
                            height: 18.6667,
                          ),
                          const SizedBox(height: 6),
                          const Text(
                            'Thêm ảnh',
                            style: TextStyle(fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _scanImage == null
                        ? const SizedBox(height: 88)
                        : Container(
                            key: const Key('scan-preview'),
                            height: 106,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              border: Border.all(
                                color: const Color(0xFFC8E0EE),
                              ),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Row(
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.memory(
                                    _scanImage!.bytes,
                                    width: 72,
                                    height: 85,
                                    fit: BoxFit.cover,
                                  ),
                                ),
                                const SizedBox(width: 7),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        _scanImage!.filename,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(fontSize: 12),
                                      ),
                                      const Text(
                                        'Đã thêm ảnh',
                                        style: TextStyle(fontSize: 11),
                                      ),
                                      InkWell(
                                        key: const Key('scan-remove'),
                                        onTap: _removeImage,
                                        child: const Text(
                                          '✕  Xóa',
                                          style: TextStyle(fontSize: 11),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                  ),
                  const SizedBox(width: 10),
                  IconButton.filled(
                    key: const Key('scan-sparkle'),
                    tooltip: 'AI đọc ảnh',
                    onPressed: _scanImage == null || _scanning
                        ? null
                        : () => _scan(categories),
                    style: IconButton.styleFrom(
                      backgroundColor: const Color(0xFF1976D2),
                      fixedSize: const Size(54, 54),
                    ),
                    icon: _scanning
                        ? const SizedBox(
                            width: 23,
                            height: 23,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const _ScanSparkleIcon(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _scanMessage ?? 'Chạm nút ✦ để AI đọc ảnh và gợi ý danh mục',
              style: const TextStyle(fontSize: 11, color: Color(0xFF427A79)),
            ),
          ],
          if (editing) ...[
            const SizedBox(height: 8),
            _optionalDetails(draft, fieldErrors),
          ],
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.center,
            child: FinMateActionButton(
              label: editing
                  ? 'Save Changes'
                  : 'Save ${draft.type.name[0].toUpperCase()}${draft.type.name.substring(1)}',
              loading: mutation.isSubmitting,
              onPressed: mutation.isSubmitting
                  ? null
                  : () => _submit(context, draft),
            ),
          ),
          if (!editing) ...[
            const SizedBox(height: 8),
            _optionalDetails(draft, fieldErrors),
          ],
        ],
      ),
    );
  }

  Widget _optionalDetails(
    TransactionDraft draft,
    Map<String, List<String>> fieldErrors,
  ) => ExpansionTile(
    key: const Key('optional-details'),
    initiallyExpanded: _optionalOpen,
    tilePadding: EdgeInsets.zero,
    title: const Text('Optional Details'),
    onExpansionChanged: (v) => _optionalOpen = v,
    children: [
      TextFormField(
        controller: _location,
        decoration: InputDecoration(
          labelText: 'Location',
          errorText: _first(fieldErrors, 'location'),
        ),
        onChanged: (v) => _update(draft.copyWith(location: v)),
      ),
      const SizedBox(height: 12),
      TextFormField(
        controller: _image,
        keyboardType: TextInputType.url,
        decoration: InputDecoration(
          labelText: 'Image URL',
          errorText: _first(fieldErrors, 'image'),
        ),
        onChanged: (v) => _update(draft.copyWith(image: v)),
      ),
    ],
  );

  void _update(TransactionDraft draft) =>
      ref.read(transactionMutationProvider.notifier).updateDraft(draft);
  Future<void> _submit(BuildContext context, TransactionDraft draft) async {
    if (!_formKey.currentState!.validate()) return;
    if (_requiresTypeSelection || _requiresDateSelection) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _requiresTypeSelection
                ? 'Hãy chọn loại giao dịch sau khi xem gợi ý AI.'
                : 'Hãy xác nhận ngày giao dịch từ ảnh trước khi lưu.',
          ),
        ),
      );
      return;
    }
    if (draft.accountId == null ||
        draft.date == null ||
        (draft.type == TransactionType.transfer
            ? draft.destinationAccountId == null ||
                  draft.destinationAccountId == draft.accountId
            : draft.categoryId == null)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Complete all required fields.')),
      );
      return;
    }
    final controller = ref.read(transactionMutationProvider.notifier);
    final result = widget.transaction == null
        ? await controller.create()
        : await controller.edit(widget.transaction!);
    if (result == null || !context.mounted) return;
    if (result.warnings.isNotEmpty) {
      await _showWarnings(context, result.warnings);
    }
    if (!context.mounted) return;
    if (widget.transaction == null) {
      context.go('/transactions');
    } else {
      context.pop();
    }
  }

  void _returnFromForm(BuildContext context) {
    if (context.canPop()) {
      context.pop();
      return;
    }
    final transaction = widget.transaction;
    context.go(
      transaction == null ? '/transactions' : '/transactions/${transaction.id}',
    );
  }

  Future<void> _showWarnings(
    BuildContext context,
    List<ReservationWarning> warnings,
  ) => showDialog<void>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text('Reservation Shortfall Warning'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'The transaction succeeded, but available balance is below funds reserved for saving goals.',
            ),
            const SizedBox(height: 12),
            for (final warning in warnings)
              ListTile(
                title: Text('Account #${warning.accountId}'),
                subtitle: Text(
                  'Current ${FinMateFormatters.money(warning.currentBalance)}\nReserved ${FinMateFormatters.money(warning.reservedBalance)}\nAvailable ${FinMateFormatters.money(warning.availableBalance)}',
                ),
              ),
          ],
        ),
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Done'),
        ),
      ],
    ),
  );
}

class _ScanSparkleIcon extends StatelessWidget {
  const _ScanSparkleIcon();
  @override
  Widget build(BuildContext context) => SizedBox(
    width: 25,
    height: 25,
    child: Stack(
      children: [
        Positioned(
          left: 2.0833,
          top: 5.7292,
          child: SvgPicture.asset(
            'assets/images/scan_sparkle_main.svg',
            width: 15.625,
            height: 16.6667,
          ),
        ),
        Positioned(
          left: 14.5833,
          top: 2.0833,
          child: SvgPicture.asset(
            'assets/images/scan_sparkle_upper.svg',
            width: 8.3333,
            height: 8.3333,
          ),
        ),
        Positioned(
          left: 16.6667,
          top: 15.625,
          child: SvgPicture.asset(
            'assets/images/scan_sparkle_lower.svg',
            width: 6.25,
            height: 6.25,
          ),
        ),
      ],
    ),
  );
}

class EditTransactionScreen extends ConsumerWidget {
  const EditTransactionScreen({required this.transactionId, super.key});
  final int transactionId;
  @override
  Widget build(BuildContext context, WidgetRef ref) => ref
      .watch(transactionDetailProvider(transactionId))
      .when(
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (_, _) => Scaffold(
          body: TransactionStatePanel(
            title: 'Unable to Edit',
            message: 'The transaction could not be loaded.',
            onRetry: () =>
                ref.invalidate(transactionDetailProvider(transactionId)),
          ),
        ),
        data: (value) => value.isCancelled
            ? const Scaffold(
                body: TransactionStatePanel(
                  title: 'Transaction Is Cancelled',
                  message: 'Cancelled transactions cannot be edited.',
                ),
              )
            : TransactionFormScreen(transaction: value),
      );
}

String? _first(Map<String, List<String>> errors, String key) {
  final values = errors[key];
  return values == null || values.isEmpty ? null : values.first;
}

bool _zero(String value) => RegExp(r'^0+(?:\.0+)?$').hasMatch(value.trim());

bool _eligibleCategory(Category category, List<Category> categories) {
  final byId = {for (final item in categories) item.id: item};
  final seen = <int>{};
  Category? current = category;
  while (current != null) {
    if (!seen.add(current.id) ||
        !current.isActive ||
        !current.isAvailableForTransactions) {
      return false;
    }
    final parentId = current.parentId;
    if (parentId == null) return true;
    current = byId[parentId];
    if (current == null) return false;
  }
  return false;
}
