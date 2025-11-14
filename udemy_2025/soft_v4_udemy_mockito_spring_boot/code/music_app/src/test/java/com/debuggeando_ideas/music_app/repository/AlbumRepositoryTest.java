package com.debuggeando_ideas.music_app.repository;

import static org.junit.jupiter.api.Assertions.assertAll;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import java.util.stream.StreamSupport;

import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;

import com.debuggeando_ideas.music_app.DataDummy;

public class AlbumRepositoryTest extends RepositorySpec {

    @Autowired
    private AlbumRepository albumRepository;

    private static final Long VALID_ID = 100L;
    private static final Long INVALID_ID = 900L;

    @Test
    @DisplayName("findById should works")
    void findById() {
        var result = albumRepository.findById(VALID_ID);
        assertTrue(result.isPresent());

        var albumResult = result.get();
        assertAll(
            () -> assertEquals("fear of the dark", albumResult.getName()),
            () -> assertEquals("iron maiden", albumResult.getAutor()),
            () -> assertEquals(280.50, albumResult.getPrice())
        );

        result = albumRepository.findById(INVALID_ID);
        assertTrue(result.isEmpty());
    }

    @Test
    @DisplayName("findAll should works")
    void findAll() {
        var result = albumRepository.findAll();
        
        boolean isEmpty = !result.iterator().hasNext();
        assertFalse(isEmpty);
        
        long count = StreamSupport.stream(result.spliterator(), false).count();
        assertEquals(2, count);
    }

    @Test
    @DisplayName("save should works")
    void save() {
        var result = albumRepository.save(DataDummy.ALBUM);
        assertEquals(DataDummy.ALBUM, result);
    }

    @Test
    @DisplayName("findByPriceBetween should works")
    void findByPriceBetween() {
        var result = albumRepository.findByPriceBetween(270.00, 271.00);
        assertEquals(1, result.size());
    }

    @Test
    @DisplayName("deleteById should works")
    void deleteById() {
       var records = albumRepository.findAll();
       long count = StreamSupport.stream(records.spliterator(), false).count();
       assertEquals(2, count);

       var albumToDelete = StreamSupport.stream(records.spliterator(), false)
                            .findFirst()
            .orElseThrow();
       albumRepository.deleteById(albumToDelete.getAlbumId());
       records = albumRepository.findAll();
       count = StreamSupport.stream(records.spliterator(), false).count();
       assertEquals(1, count);
    }
    
}
