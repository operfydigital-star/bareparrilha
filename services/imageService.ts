import { supabase } from '../supabaseConfig';
import { SupabaseDataService } from './supabaseDataService';

export interface UploadImageResult {
  success: boolean;
  imageUrl?: string;
  error?: string;
}

export class ImageService {
  private static getBucketName(): string {
    const envName = (import.meta as any).env?.VITE_SUPABASE_BUCKET_NAME;
    return envName && typeof envName === 'string' && envName.trim() ? envName.trim() : 'ficha-images';
  }
  
  /**
   * Faz upload de uma imagem para o Supabase Storage
   * @param file - Arquivo de imagem
   * @param fichaId - ID da ficha técnica
   * @returns Promise com resultado do upload
   */
  static async uploadImage(file: File, fichaId: string): Promise<UploadImageResult> {
    try {
      // Validar tipo de arquivo
      if (!file.type.startsWith('image/')) {
        return {
          success: false,
          error: 'Arquivo deve ser uma imagem'
        };
      }

      // Validar tamanho (máximo 5MB)
      const maxSize = 5 * 1024 * 1024; // 5MB
      if (file.size > maxSize) {
        return {
          success: false,
          error: 'Imagem deve ter no máximo 5MB'
        };
      }

      // Gerar nome único para o arquivo
      const fileExtension = file.name.split('.').pop();
      const fileName = `${fichaId}_${Date.now()}.${fileExtension}`;
      const filePath = `fichas/${fileName}`;

      console.log('Iniciando upload da imagem:', { fileName, fileSize: file.size });

      // Usar o bucket correto
      const bucketName = this.getBucketName();
      const bucket = supabase.storage.from(bucketName);

      // Fazer upload para o Supabase Storage
      const { error: uploadError } = await bucket.upload(filePath, file, { upsert: true });
      if (uploadError) {
        console.error('Erro no upload do Supabase:', uploadError);
        const message = uploadError.message?.includes('Bucket not found')
          ? `Bucket não encontrado: verifique se o bucket '${bucketName}' existe no Supabase Storage ou configure VITE_SUPABASE_BUCKET_NAME`
          : `Erro no upload: ${uploadError.message}`;
        return { success: false, error: message };
      }

      // Obter URL pública
      const { data: publicData } = bucket.getPublicUrl(filePath);
      const publicUrl = publicData?.publicUrl || '';

      // Atualizar URL da imagem na ficha (banco)
      try {
        await SupabaseDataService.updateFichaImage(fichaId, publicUrl);
      } catch (e) {
        console.warn('Upload ok, mas falhou ao atualizar URL no banco:', e);
      }

      return { success: true, imageUrl: publicUrl };

    } catch (error) {
      console.error('Erro inesperado no upload:', error);
      return {
        success: false,
        error: 'Erro inesperado durante o upload'
      };
    }
  }

  /**
   * Remove uma imagem do Supabase Storage
   * @param imageUrl - URL da imagem a ser removida
   * @returns Promise com resultado da remoção
   */
  static async deleteImage(imageUrl: string): Promise<{ success: boolean; error?: string }> {
    try {
      const bucketName = this.getBucketName();
      // A URL pública segue o padrão: https://<project>.supabase.co/storage/v1/object/public/<bucket>/<path>
      const prefix = `/storage/v1/object/public/${bucketName}/`;
      const idx = imageUrl.indexOf(prefix);
      const filePath = idx >= 0 ? imageUrl.substring(idx + prefix.length) : '';

      if (!filePath) {
        return { success: false, error: 'Caminho da imagem inválido' };
      }

      console.log('Removendo imagem:', filePath);

      const { error } = await supabase.storage
        .from(bucketName)
        .remove([filePath]);

      if (error) {
        console.error('Erro ao remover imagem:', error);
        return {
          success: false,
          error: `Erro ao remover imagem: ${error.message}`
        };
      }

      console.log('Imagem removida com sucesso');
      return { success: true };

    } catch (error) {
      console.error('Erro inesperado ao remover imagem:', error);
      return {
        success: false,
        error: 'Erro inesperado ao remover imagem'
      };
    }
  }

  /**
   * Cria o bucket se não existir (para desenvolvimento)
   */
  static async ensureBucketExists(): Promise<void> {
    try {
      const bucketName = this.getBucketName();
      const { data: buckets } = await supabase.storage.listBuckets();
      const bucketExists = buckets?.some(bucket => bucket.name === bucketName);

      if (!bucketExists) {
        console.log('Bucket não encontrado. Crie manualmente no Dashboard do Supabase:', bucketName);
      }
    } catch (error) {
      console.error('Erro ao verificar bucket:', error);
    }
  }
}