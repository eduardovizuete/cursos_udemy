package com.debuggeando_ideas.music_app.controller;

import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.mock.mockito.MockBean;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.request.MockMvcRequestBuilders;

import com.debuggeando_ideas.music_app.DataDummy;
import com.debuggeando_ideas.music_app.service.IAlbumService;
import com.fasterxml.jackson.databind.ObjectMapper;

import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.*;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

import java.util.NoSuchElementException;

public class AlbumControllerStatus400Test extends AlbumControllerSpec {

    @Autowired
    MockMvc mockMvc;

    @MockBean
    IAlbumService albumServiceMock;

    ObjectMapper objectMapper;

    private static final Long INVALID_ID = 2L;
    private static final String RESOURCE_PATH = "/v1/album";

    @BeforeEach
    public void init() {
        objectMapper = new ObjectMapper();
    }

    @BeforeEach
    public void setupMocks() {
        when(albumServiceMock.findById(eq(INVALID_ID)))
                .thenThrow(NoSuchElementException.class);

        when(albumServiceMock.save(eq(DataDummy.ALBUM_DTO_INVALID)))
                .thenReturn(DataDummy.ALBUM_DTO_INVALID);
    }

    @Test
    @DisplayName("call findByid should response status 404")
    public void findById() throws Exception {
        final var uri = RESOURCE_PATH + "/" + INVALID_ID;
        mockMvc.perform(
                get(uri).contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isNotFound());

        verify(albumServiceMock, times(1)).findById(eq(INVALID_ID));
    }

    @Test
    @DisplayName("call save should response status 400")
    public void save() throws Exception {
        mockMvc.perform(
                post(RESOURCE_PATH)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(DataDummy.ALBUM_DTO_INVALID)))
                .andExpect(status().isBadRequest())
                .andExpect(content().contentType(MediaType.APPLICATION_JSON))
                .andExpect(jsonPath("$.code").value(400))
                .andExpect(jsonPath("$.status").value("BAD_REQUEST"))
                .andExpect(jsonPath("$.errors").isMap())
                .andExpect(jsonPath("$.errors.name").value("Must start with Upper"))
                .andExpect(jsonPath("$.errors.autor").value("Must start with Upper"));
        
        verify(albumServiceMock, never())
                .save(eq(DataDummy.ALBUM_DTO_INVALID));
    }

    @Test
    @DisplayName("call update should response status 404")
    public void update() throws Exception {
        final var uri = RESOURCE_PATH + "/" + INVALID_ID;
        final var albumToUpdate = DataDummy.ALBUM_DTO;
        albumToUpdate.setAutor("Autor updated");

        when(albumServiceMock.update(eq(albumToUpdate), eq(INVALID_ID)))
                .thenThrow(NoSuchElementException.class);

        mockMvc.perform(
                put(uri)
                        .contentType(MediaType.APPLICATION_JSON)
                        .content(objectMapper.writeValueAsString(albumToUpdate)))
                .andExpect(status().isNotFound())
                .andExpect(content().contentType(MediaType.APPLICATION_JSON));

        verify(albumServiceMock, times(1))
                .update(eq(albumToUpdate), eq(INVALID_ID));
    }

    @Test
    @DisplayName("call delete should response status 404")
    public void delete() throws Exception {
        final var uri = RESOURCE_PATH + "/" + INVALID_ID;
        
        doThrow(NoSuchElementException.class)
                .when(albumServiceMock)
                .delete(eq(INVALID_ID));

        mockMvc.perform(
                MockMvcRequestBuilders.delete(uri)
                        .contentType(MediaType.APPLICATION_JSON))
                .andExpect(status().isNotFound())
                .andExpect(content().contentType(MediaType.APPLICATION_JSON));

        verify(albumServiceMock, times(1))
                .delete(eq(INVALID_ID));
    }

}
