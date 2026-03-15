import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/cupertino.dart';
import 'package:mepov/cores/config/exeptions/custom_exception.dart';
import 'package:mepov/cores/models/cart_data.dart';
import 'package:mepov/cores/models/refundable_sale.dart';
import 'package:mepov/cores/models/sale_item.dart';
import 'package:mepov/features/refund/controller/refund_controller.dart';
import 'package:mepov/features/sale/home/controller/sale_controller.dart';

part 'refund_event.dart';
part 'refund_state.dart';

// ─────────────────────────────────────────────
//  REFUND BLOC
// ─────────────────────────────────────────────

class RefundBloc extends Bloc<RefundEvent, RefundState> {
  final RefundController _controller;

  RefundBloc(this._controller) : super(const RefundInitial()) {
    on<RefundInit>(_onInit);
    on<RefundSearch>(_onSearch);
    on<RefundSelectSale>(_onSelectSale);
    on<RefundUpdateItem>(_onUpdateItem);
    on<RefundSubmit>(_onSubmit);
    on<RefundReset>(_onReset);
  }

  // ───────────────────────────────────────────
  //  INIT — charge les ventes remboursables
  // ───────────────────────────────────────────

  Future<void> _onInit(RefundInit event, Emitter<RefundState> emit) async {
    emit(const RefundLoading());
    try {
      final sales = await _controller.getRefundableSales();
      emit(
        RefundReady(
          allSales: sales,
          filteredSales: sales,
          query: '',
          selectedSale: null,
          saleItems: const [],
          selectedItems: const {},
          isLoadingItems: false,
          isSubmitting: false,
        ),
      );
    } catch (e) {
      emit(RefundError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  SEARCH — filtre côté client
  // ───────────────────────────────────────────

  Future<void> _onSearch(RefundSearch event, Emitter<RefundState> emit) async {
    if (state is! RefundReady) return;
    final current = state as RefundReady;

    final q = event.query.toLowerCase().trim();
    final filtered = q.isEmpty
        ? current.allSales
        : current.allSales.where((s) {
            final idMatch = s.id.toString().contains(q);
            final nameMatch = s.customerName?.toLowerCase().contains(q) ?? false;
            return idMatch || nameMatch;
          }).toList();

    emit(
      RefundReady(
        allSales: current.allSales,
        filteredSales: filtered,
        query: event.query,
        selectedSale: current.selectedSale,
        saleItems: current.saleItems,
        selectedItems: current.selectedItems,
        isLoadingItems: current.isLoadingItems,
        isSubmitting: false,
      ),
    );
  }

  // ───────────────────────────────────────────
  //  SELECT SALE — charge les articles
  // ───────────────────────────────────────────

  Future<void> _onSelectSale(RefundSelectSale event, Emitter<RefundState> emit) async {
    if (state is! RefundReady) return;
    final current = state as RefundReady;

    // Désélection si on reclique la même vente
    if (current.selectedSale?.id == event.sale.id) {
      emit(
        RefundReady(
          allSales: current.allSales,
          filteredSales: current.filteredSales,
          query: current.query,
          selectedSale: null,
          saleItems: const [],
          selectedItems: const {},
          isLoadingItems: false,
          isSubmitting: false,
        ),
      );
      return;
    }

    emit(
      RefundReady(
        allSales: current.allSales,
        filteredSales: current.filteredSales,
        query: current.query,
        selectedSale: event.sale,
        saleItems: const [],
        selectedItems: const {},
        isLoadingItems: true,
        isSubmitting: false,
      ),
    );

    try {
      final items = await _controller.getSaleItems(event.sale.id);
      if (state is! RefundReady) return;
      final s = state as RefundReady;
      emit(
        RefundReady(
          allSales: s.allSales,
          filteredSales: s.filteredSales,
          query: s.query,
          selectedSale: s.selectedSale,
          saleItems: items,
          selectedItems: const {},
          isLoadingItems: false,
          isSubmitting: false,
        ),
      );
    } catch (e) {
      emit(RefundError(_extractMessage(e)));
    }
  }

  // ───────────────────────────────────────────
  //  UPDATE ITEM — sélection / quantité
  // ───────────────────────────────────────────

  Future<void> _onUpdateItem(RefundUpdateItem event, Emitter<RefundState> emit) async {
    if (state is! RefundReady) return;
    final current = state as RefundReady;

    final updated = Map<int, int>.from(current.selectedItems);
    if (event.quantity <= 0) {
      updated.remove(event.productId);
    } else {
      updated[event.productId] = event.quantity;
    }

    emit(
      RefundReady(
        allSales: current.allSales,
        filteredSales: current.filteredSales,
        query: current.query,
        selectedSale: current.selectedSale,
        saleItems: current.saleItems,
        selectedItems: updated,
        isLoadingItems: false,
        isSubmitting: false,
      ),
    );
  }

  // ───────────────────────────────────────────
  //  SUBMIT
  // ───────────────────────────────────────────

  Future<void> _onSubmit(RefundSubmit event, Emitter<RefundState> emit) async {
    if (state is! RefundReady) return;
    final current = state as RefundReady;

    if (current.selectedItems.isEmpty) {
      emit(RefundError('Sélectionnez au moins un article à rembourser'));
      emit(current); // restaure l'état
      return;
    }

    emit(
      RefundReady(
        allSales: current.allSales,
        filteredSales: current.filteredSales,
        query: current.query,
        selectedSale: current.selectedSale,
        saleItems: current.saleItems,
        selectedItems: current.selectedItems,
        isLoadingItems: false,
        isSubmitting: true,
      ),
    );

    try {
      final cartItems = current.toCartDataList();
      final total = current.totalRefund;

      await _controller.storeRefund(
        cartItems,
        RefundData(
          brut: total,
          net: total,
          discount: 0,
          description: event.description,
          saleId: current.selectedSale!.id,
        ),
      );

      emit(const RefundCompleted());
    } catch (e) {
      emit(RefundError(_extractMessage(e)));
      emit(
        RefundReady(
          allSales: current.allSales,
          filteredSales: current.filteredSales,
          query: current.query,
          selectedSale: current.selectedSale,
          saleItems: current.saleItems,
          selectedItems: current.selectedItems,
          isLoadingItems: false,
          isSubmitting: false,
        ),
      );
    }
  }

  // ───────────────────────────────────────────
  //  RESET
  // ───────────────────────────────────────────

  Future<void> _onReset(RefundReset event, Emitter<RefundState> emit) async {
    add(const RefundInit());
  }

  String _extractMessage(dynamic e) {
    if (e is CustomException) {
      debugPrint(e.message);
      return e.message;
    }
    return 'Une erreur est survenue';
  }
}
