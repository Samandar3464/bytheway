import { useMutation, useQueryClient } from '@tanstack/react-query';
import { post } from '../api/client';

interface AdminAction {
  path: string;
  body?: object;
}

/** Amaldan keyin ro'yxatlar serverdan qayta olinadi, chunki bitta amal bir nechtasini o'zgartiradi. */
export function useAdminAction() {
  const queries = useQueryClient();
  return useMutation({
    mutationFn: ({ path, body }: AdminAction) => post(path, body),
    onSuccess: () => queries.invalidateQueries(),
  });
}
