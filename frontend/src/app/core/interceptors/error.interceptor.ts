import { HttpInterceptorFn } from '@angular/common/http';
import { catchError, throwError } from 'rxjs';

export const errorInterceptor: HttpInterceptorFn = (req, next) => {
  return next(req).pipe(
    catchError((err) => {
      const apiMessage =
        err?.error?.message ||
        (err?.error?.details ? Object.values(err.error.details).join(', ') : null) ||
        err?.message ||
        'Une erreur est survenue';
      return throwError(() => new Error(String(apiMessage)));
    })
  );
};
