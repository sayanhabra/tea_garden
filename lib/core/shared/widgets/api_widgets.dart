// // Simplified ApiStateWidget with better error handling
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';

// class ApiStateWidget<T> extends ConsumerWidget {
//   const ApiStateWidget({
//     super.key,
//     required this.provider,
//     required this.data,
//     this.loading,
//     this.error,
//     this.onRetry,
//   });

//   final AutoDisposeFutureProvider<T> provider;
//   final Widget Function(T data, WidgetRef ref) data;
//   final Widget Function()? loading;
//   final Widget Function(Object error)? error;
//   final VoidCallback? onRetry;

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     final asyncValue = ref.watch(provider);

//     return asyncValue.when(
//       data: (data) {
//         if (data == null) {
//           return _buildEmptyState();
//         }
//         return this.data(data, ref);
//       },
//       error: (error, stack) {
//         // ignore: unnecessary_null_comparison
//         return error != null
//             ? (this.error?.call(error) ?? _buildDefaultError(error, onRetry))
//             // ignore: dead_code
//             : _buildEmptyState();
//       },
//       loading: () =>
//           loading?.call() ?? const Center(child: CircularProgressIndicator()),
//     );
//   }

//   Widget _buildEmptyState() => const Center(child: Text('No data available'));

//   Widget _buildDefaultError(Object error, VoidCallback? onRetry) {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Text('Error: ${error.toString()}'),
//           if (onRetry != null)
//             TextButton(onPressed: onRetry, child: const Text('Retry')),
//         ],
//       ),
//     );
//   }
// }

// lib/core/shared/widgets/api_state_widget.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

// Type alias for better readability
typedef FutureProviderType<T> = ProviderListenable<AsyncValue<T>>;

class ApiStateWidget<T> extends ConsumerWidget {
  const ApiStateWidget({
    super.key,
    required this.provider,
    required this.data,
    this.loading,
    this.error,
    this.empty,
    this.onRetry,
    this.skipLoadingOnReload = false,
  });

  final ProviderListenable<AsyncValue<T>> provider;
  final Widget Function(T data, WidgetRef ref) data;
  final Widget Function()? loading;
  final Widget Function(Object error, VoidCallback onRetry)? error;
  final Widget Function()? empty;
  final VoidCallback? onRetry;
  final bool skipLoadingOnReload;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncValue = ref.watch(provider);

    return asyncValue.when(
      data: (data) {
        if (data == null || (data is List && (data as List).isEmpty)) {
          return empty?.call() ?? _buildEmptyState();
        }
        return this.data(data, ref);
      },
      error: (error, stack) {
        return (this.error?.call(error, () => _onRetry(ref)) ??
            _buildDefaultError(error, () => _onRetry(ref)));
      },
      loading: () =>
          loading?.call() ?? const Center(child: CircularProgressIndicator()),
    );
  }

  void _onRetry(WidgetRef ref) {
    if (onRetry != null) {
      onRetry!();
    } else {
      // For autoDispose providers, we can invalidate
      if (provider is AutoDisposeFutureProvider<T>) {
        ref.invalidate(provider as AutoDisposeFutureProvider<T>);
      } else if (provider is FutureProvider<T>) {
        ref.invalidate(provider as FutureProvider<T>);
      }
    }
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox, size: 48, color: Colors.grey),
          SizedBox(height: 8),
          Text('No data available', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildDefaultError(Object error, VoidCallback onRetry) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 8),
            Text(
              'Error: ${error.toString()}',
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[700],
                foregroundColor: Colors.white,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

// For Family Providers with autoDispose
class ApiStateFamilyWidget<T, P> extends ConsumerWidget {
  const ApiStateFamilyWidget({
    super.key,
    required this.provider,
    required this.param,
    required this.data,
    this.loading,
    this.error,
    this.empty,
    this.onRetry,
  });

  final AutoDisposeFutureProviderFamily<T, P> provider;
  final P param;
  final Widget Function(T data, WidgetRef ref) data;
  final Widget Function()? loading;
  final Widget Function(Object error, VoidCallback onRetry)? error;
  final Widget Function()? empty;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncValue = ref.watch(provider(param));

    return asyncValue.when(
      data: (data) {
        if (data == null || (data is List && (data as List).isEmpty)) {
          return empty?.call() ?? _buildEmptyState();
        }
        return this.data(data, ref);
      },
      error: (error, stack) {
        return (this.error?.call(error, () => _onRetry(ref)) ??
            _buildDefaultError(error, () => _onRetry(ref)));
      },
      loading: () =>
          loading?.call() ?? const Center(child: CircularProgressIndicator()),
    );
  }

  void _onRetry(WidgetRef ref) {
    if (onRetry != null) {
      onRetry!();
    } else {
      ref.invalidate(provider(param));
    }
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox, size: 48, color: Colors.grey),
          SizedBox(height: 8),
          Text('No data available', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildDefaultError(Object error, VoidCallback onRetry) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 8),
            Text(
              'Error: ${error.toString()}',
              style: const TextStyle(color: Colors.red),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: onRetry,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green[700],
                foregroundColor: Colors.white,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
